global _start

section .data
    msg_entrada db "Digite o nome do arquivo de entrada: ", 0
    msg_saida   db "Digite o nome do arquivo de saída: ", 0
    hex_digits  db "0123456789ABCDEF"
section .bss
    nome_entrada resb 256
    nome_saida   resb 256
    byte_arq     resb 1
    buffer_hex   resb 16
    buffer_utf   resb 4
    descr_entrada resq 1
    descr_saida   resq 1
    code_point    resq 1

; Todos os parâmetros devem ser passados pela pilha
; Registrador caller saved (sujeito às alterações durante chamada de função): r8, r9, r10, r11, rax, rcx, rdx, rdi, rsi.
section .text
_start:
    ; ============== MAIN ==============

    ; Exibe mensagem solicitando arquivo de entrada
    lea rax, [msg_entrada]
    push rax
    call escreve_string


    ; 1. Ler nomes dos arquivos

    lea rax, [nome_entrada]     ; Pega o endereço de 'nome_entrada'
    push rax                    ; Parâmetro endereço do buffer
    push 256                    ; Parâmetro: tamanho máximo
    call le_string              

    ; Abrir entrada e saída

    lea rax, [nome_entrada]     ; Endereço onde o nome foi salvo
    push rax                    ; Parâmetro: nome do arquivo
    push 0                      ; Parâmetro: 0 = modo leitura (O_RDONLY)
    call abre_arquivo           
    mov [descr_entrada], rax    ; Guarda o rax retornado do arquivo aberto na variável 'descr_entrada'


    ; Exibe mensagem solicitando arquivo de saída
    lea rax, [msg_saida]
    push rax
    call escreve_string

    ; Ler o nome do arquivo de saída digitado pelo usuário

    lea rax, [nome_saida]       ; Endereço de 'nome_saida'
    push rax                    ; 1º parâmetro: endereço do buffer
    push 256                    ; 2º parâmetro: tamanho máximo 
    call le_string              

    ; Criar ou sobrescrever o arquivo de saída para escrita (modo 577)
    
    lea rax, [nome_saida]       ; Endereço onde o nome foi salvo
    push rax                    ; 1º parâmetro: nome do arquivo
    push 577                    ; 2º parâmetro: 577 = O_WRONLY , O_CREAT , O_TRUNC)
    call abre_arquivo           
    mov [descr_saida], rax      

    .while: ;do{ criar_code_point() } while(rax >= 0)
        call criar_code_point
        
        cmp rax, 0
        jl .fim_while
        ; aqui rax >= 0, ou seja, criamos um code point
        

        push rax ; int valor
        lea rax, [buffer_hex] ; endereço de buffer_hex
        push rax ; char* buffer
        
        call gera_string_hexadecimal

        ; Grava a string hexadecimal no arquivo de saída
        push qword [descr_saida]
        lea rax, [buffer_hex]
        push rax

        call grava_string_arquivo

        jmp .while
    .fim_while:
    
    ; Fechar os dois arquivos antes de encerrar o programa

    push qword [descr_entrada]  ; Passa o ID do arquivo de entrada
    call fecha_arquivo          
    push qword [descr_saida]    ; Passa o ID do arquivo de saída
    call fecha_arquivo          


    mov rax, 60
    mov rdi, 0
    syscall

    ; ============== FUNÇÕES ==============
    ; :

    le_string:
        ; le_string(char* buffer, int tam_max)
        ; Lê uma linha de stdin, 1 byte por vez, até ENTER ou até encher o buffer.
        ; Guarda a string com NUL no final (sem o LF) e devolve em RAX a qtd de caracteres.
        pop r10                     ; endereço de retorno
        pop r9                      ; 2º parâmetro: tam_max
        pop r8                      ; 1º parâmetro: char* buffer (início)

        dec r9                      ; reserva 1 byte para o NUL
        add r9, r8                  ; r9 = endereço limite dos caracteres
        mov rsi, r8                 ; rsi = onde o próximo byte será gravado

    .le_char:
        cmp rsi, r9
        jae .termina                ; buffer cheio

        mov rax, 0                  ; sys_read
        mov rdi, 0                  ; stdin
        mov rdx, 1                  ; um byte
        syscall                     ; read(0, rsi, 1)

        cmp rax, 1
        jne .termina                ; fim da entrada ou erro

        cmp byte [rsi], 10
        je .termina                 ; ENTER: o LF não é guardado (o NUL vai no lugar dele)

        inc rsi
        jmp .le_char

    .termina:
        mov byte [rsi], 0           ; NUL no final
        mov rax, rsi
        sub rax, r8                 ; rax = quantidade de caracteres lidos
        push r10                    ; restaura o endereço de retorno
        ret





    escreve_string:

        ; Recupera o endereço de retorno
        pop r10

        ; Recupera o argumento
        pop rsi

        ; Guarda o endereço inicial do buffer
        mov r9, rsi

        ; Inicializa o contador
        xor rdx, rdx

        ; Descobre o tamaho da string
        .conta: 
        cmp byte [rsi], 0
        je .escreve

        inc rsi
        inc rdx
        jmp .conta

        .escreve:
        ; syscall write
        mov rax, 1
        mov rdi, 1
        mov rsi, r9
        syscall

    ; Restaura o endereço de retorno
        push r10
        ret


    abre_arquivo:
        pop r10                     ; Guarda endereço de retorno
        pop rsi                     ; 2º parâmetro: int modo_abertura (0 ou 577)
        pop rdi                     ; 1º parâmetro: char* nome_arquivo

        mov rax, 2                  ; sys_open
        mov rdx, 438                ; permissões (0666 octal)
        syscall                     ; Retorna o descritor do arquivo em RAX

        push r10                    ; Restaura endereço de retorno
        ret






    fecha_arquivo:
    pop r10         ;  Tira o endereço de retorno do topo da pilha
    pop rdi         ;  Coloca o  único parâmetro em RDI

    mov rax, 3      ;  Diz ao Linux qual operação queremos sys_close 
    syscall         ;  Chama o Linux para fechar o arquivo

    push r10        ;  Devolve o endereço de retorno para o topo da pilha
    ret             ;  Sai da função e volta para onde foi chamada

    le_byte_arquivo:
        ; le_byte_arquivo(int descritor_arquivo, char* byte_arq);
        ; Lê um byte do arquivo com sys_read. Devolve em RAX a quantidade de bytes lidos; retorno 0 indica fim do arquivo.
        pop r10 ; o topo da pilha guarda endereço de retorno

        pop rsi ; byte_arq
        pop rdi ; descriteor_arquivo
        mov rax, 0 ; read
        mov rdx, 1 ; ler um byte
        syscall

        push r10 ; restaurar endereço de retorno
        ret ; RAX = quantidade de bytes lidos

    criar_code_point:
        ; Lê automaticamente os próximos bytes sequenciais que forma um único caractere
        ; return: o code point do caractere, se leitura for sucesso 
        ;       : -1, cc 
        push qword [descr_entrada] ; int descritor_arquivo
        lea rax, [byte_arq] ; endereço de byte_arq
        push rax; char* byte_arq
        call le_byte_arquivo ; le_byte_arquivo(int descritor_arquivo, char* byte_arq)
        cmp rax, 1
        jne .eof ; erro de leitura
        movzx rax, byte [byte_arq]
        ; agora rax contém primeiro byte de arquivo

        .if1: ; desnecessário, apenas para organização.
            cmp rax, 11110000b
            jb .if2 ;sem considerar sinal
            ; caso 4 bytes (rax = 11110xxx)
            ; precisamos ler mais 3 bytes do arquivo
            and rax, 00000111b
            mov [code_point], rax
            mov rcx, 3
            jmp .le_default

        .if2:
            cmp rax, 11100000b
            jb .if3
            ; caso 3 bytes (rax = 1110xxxx)
            ;  ler mais 2 bytes do arquivo
            and rax, 00001111b
            mov [code_point], rax
            mov rcx, 2
            jmp .le_default
        
        .if3:
            cmp rax, 11000000b
            jb .if4
            ; caso 2 bytes (rax = 110xxxxx)
            ; precisamos ler mais 1 bytes do arquivo
            and rax, 00011111b
            mov [code_point], rax
            mov rcx, 1
            jmp .le_default


        .if4:
            ; caso 1 byte (al = 0xxxxxxx)
            ; al contém o único byte que precisamos. Precisamos ler mas 0 bytes.
            mov [code_point], rax
            jmp .fim

        .le_default:
            ; ler um byte de tipo 10xxxxxx n vezes. n deve está no rcx. Cada leitura shifta code_point 6 bits para esquerda e guarda ultimos 6 bits no final do code_point. 
            push rcx ; guarda rcx, pois pode ser alterado durante sys_read 
            
            push qword [descr_entrada] ; int descritor_arquivo
            lea rax, [byte_arq] ; endereço de byte_arq
            push rax; char* byte_arq
            call le_byte_arquivo ; le_byte_arquivo(int descritor_arquivo, char* byte_arq)

            pop rcx ; posso restaurar rcx agora.

            cmp rax, 1 ; se sys_read não le um byte, é pq acabou arquivo.
            jne .eof ; eof

            and byte [byte_arq], 00111111b
            shl qword [code_point], 6
            movzx rax, byte [byte_arq]
            add [code_point], rax
            
            loop .le_default

        .fim:
        mov rax, [code_point]
        ret

        .eof:
        mov rax, -1
        ret

    grava_string_arquivo:
    
        pop r10
        pop rsi
        pop rdi

        mov r9, rdi
        mov r8, rsi
        xor rdx, rdx

    .conta:
        cmp byte [rsi], 0
        je .grava

        inc rsi
        inc rdx
        jmp .conta

    .grava:
        mov rax, 1
        mov rdi, r9
        mov rsi, r8
        syscall

        push r10
        ret 

    
    gera_string_hexadecimal:
        ; gera_string_hexadecimal(int valor, char* buffer) Converte o valor para hexadecimal maiúsculo comprefixo 0x, acrescenta LF e termina a string com NUL.
        pop rsi ; endereço de retorno guardado no rsi

        pop r9 ; endereço do buffer
        pop r8 ; valor

        ; Escreve o prefixo 0x
        mov byte [r9], '0'      ; Escreve o caractere 0 na primeira posição do buffer.
        mov byte [r9 + 1], 'x'  ; Escreve o caractere x na posição seguinte

        ; Começaremos a armazenar os dígitos na posição 2
        mov r10, 2 ; r10 sera utilizado com índice do buffer

        ; Caso especial: valor igual a zero
        cmp r8, 0
        jne .converte

        mov byte [r9 + r10], '0'
        inc r10
        jmp .inverte

    .converte:
        mov r11, 16              ; divisor

    .loop:
        mov rax, r8              
        xor rdx, rdx             ; Zera RDX
        div r11                  ; RAX = quociente, RDX = resto

        mov r8, rax              ; guarda o quociente

        ; Converte o resto em caractere hexadecimal
        mov rdi, hex_digits
        mov al, [rdi + rdx]

        ; Armazena o dígito
        mov [r9 + r10], al
        inc r10

        ; Se o quociente for zero, terminou
        cmp r8, 0
        jne .loop

    .inverte:
        ; Inverte os dígitos hexadecimal
        mov r8, 2                ; início dos dígitos
        mov r11, r10
        dec r11                  ; último dígito

    .loop_inverte:
        ; [r9+0] = 0
        ; [r9+1] = x
        ; [r9+r8] = -|
        ;  ...       } dígitos invertidos
        ; [r9+11]   _|
    
        cmp r8, r11
        jge .finaliza
        ; swap dígito do [r9+r8] e [r9+r11]
        mov al, [r9 + r8]
        mov dl, [r9 + r11]

        mov [r9 + r8], dl
        mov [r9 + r11], al

        inc r8
        dec r11
        jmp .loop_inverte

    .finaliza:
        ; Acrescenta LF
        mov byte [r9 + r10], 10
        inc r10

        ; Acrescenta NUL
        mov byte [r9 + r10], 0

        push rsi
        ret