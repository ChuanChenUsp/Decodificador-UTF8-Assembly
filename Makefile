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
	./tarefa3-Grupo2 <teste1_ascii.txt

test2: tarefa3-Grupo2 teste2_multibyte.txt
	./tarefa3-Grupo2 <teste2_multibyte.txt

test3: tarefa3-Grupo2 teste3_misto.txt
	./tarefa3-Grupo2 <teste3_misto.txt


.PHONY: all clean run run-shared run-static test install
