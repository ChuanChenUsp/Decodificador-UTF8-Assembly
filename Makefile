all: tarefa3-Grupo2.o tarefa3-Grupo2

# =========================
# Objeto
# =========================
tarefa3-Grupo2.o: tarefa3-Grupo2.asm
	nasm -f elf64 tarefa3-Grupo2.asm -o tarefa3-Grupo2.o

# =========================
# Executável
# =========================
tarefa3-Grupo2: tarefa3-Grupo2.o
	ld tarefa3-Grupo2.o -o tarefa3-Grupo2

# =========================
# Executar aplicação
# =========================
run: tarefa3-Grupo2
	./tarefa3-Grupo2

# =========================
# Limpeza
# =========================
clean:
	rm -rf tarefa3-Grupo2 tarefa3-Grupo2.o

# =========================
# Testes
# =========================
test1: tarefa3-Grupo2 teste1_ascii.txt
	(echo "teste1_ascii.txt"; echo "minha_saida.txt") | ./tarefa3-Grupo2
	diff teste1_ascii_saida.txt minha_saida.txt

test2: tarefa3-Grupo2 teste2_multibyte.txt
	(echo "teste2_multibyte.txt"; echo "minha_saida.txt") | ./tarefa3-Grupo2
	diff teste2_multibyte_saida.txt minha_saida.txt

test3: tarefa3-Grupo2 teste3_misto.txt
	(echo "teste3_misto.txt"; echo "minha_saida.txt") | ./tarefa3-Grupo2
	diff teste3_misto_saida.txt minha_saida.txt


.PHONY: all clean run run-shared run-static test install