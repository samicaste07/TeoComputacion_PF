CC     = gcc
CFLAGS = -Wall -O2

PROGS = calc_bin

all: $(PROGS)

calc_bin: calc_bin.tab.c calc_bin.lex.c
	$(CC) $(CFLAGS) -o $@ $^

calc_bin.tab.c calc_bin.tab.h: calc_bin.y
	bison -d -v -o calc_bin.tab.c calc_bin.y

calc_bin.lex.c: calc_bin.l calc_bin.tab.h
	flex -o calc_bin.lex.c calc_bin.l

test: all
	@./calc_bin < tests/calc_bin/entrada.txt > tests/calc_bin/salida.txt
	@diff -u tests/calc_bin/esperado.txt tests/calc_bin/salida.txt && echo "calc_bin: OK"

clean:
	rm -f $(PROGS) *.tab.c *.tab.h *.lex.c *.output tests/*/salida.txt

.PHONY: all test clean
