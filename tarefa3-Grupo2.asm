
; Esqueleto NASM x86-64 Linux

global _start

section .data
    msg_entrada db "Digite o nome do arquivo de entrada: ", 0
    msg_saida   db "Digite o nome do arquivo de saída: ", 0

section .bss
    nome_entrada resb 256
    nome_saida   resb 256
    byte_arq     resb 1
    buffer_hex   resb 16
    descr_entrada resq 1
    descr_saida   resq 1
    code_point    resq 1

section .text
; Parâmetro	Registrador
; 1º	    rdi
; 2º	    rsi
_start:
    mov rdi, nome_entrada
    mov rsi, 256
    call .le_string
    
    mov rax, 1 ;write
    mov rdi, 1 ;1 = stdout
    mov rsi, nome_entrada;endereço de string que vou imprimir
    mov rdx, 1 ;comprimento de string imprimido
    syscall
    
    ; TODO: solicitar e ler nome do arquivo de entrada
    ; TODO: solicitar e ler nome do arquivo de saída
    ; TODO: abrir arquivos usando abre_arquivo
    
    ; TODO: loop de leitura byte a byte
    .le_string: ; le_string(char* buffer, int tam_max)
        mov rdx, rsi,
        mov rsi, rdi
        mov rax, 0
        mov rdi, 0
        syscall
        ret
    
    ; TODO: determinar se a sequência UTF-8 possui 1, 2, 3 ou 4 bytes
    ; TODO: combinar bits para reconstruir o code point
    ; TODO: chamar gera_string_hexadecimal e grava_string_arquivo
    ; TODO: fechar os arquivos e encerrar com sys_exit
    ;jmp fim_programa

