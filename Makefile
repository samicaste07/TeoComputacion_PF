CC       = gcc
CFLAGS   = -Wall -O2
CXX      = g++
CXXFLAGS = -Wall -O2 -std=c++17

PROGS = calc_bin cpp2py

all: $(PROGS)

# ---------- calc_bin (C) ----------
calc_bin: calc_bin.tab.c calc_bin.lex.c
	$(CC) $(CFLAGS) -o $@ $^

calc_bin.tab.c calc_bin.tab.h: calc_bin.y
	bison -d -v -o calc_bin.tab.c calc_bin.y

calc_bin.lex.c: calc_bin.l calc_bin.tab.h
	flex -o calc_bin.lex.c calc_bin.l

# ---------- cpp2py (acciones en C++) ----------
cpp2py: cpp2py.tab.cpp cpp2py.lex.cpp
	$(CXX) $(CXXFLAGS) -o $@ $^

cpp2py.tab.cpp cpp2py.tab.hpp: cpp2py.y
	bison -d -v --report=state,solved -o cpp2py.tab.cpp cpp2py.y

cpp2py.lex.cpp: cpp2py.l cpp2py.tab.hpp
	flex -o cpp2py.lex.cpp cpp2py.l

# ---------- pruebas ----------
test: all
	@./calc_bin < tests/calc_bin/entrada.txt > tests/calc_bin/salida.txt
	@diff -u tests/calc_bin/esperado.txt tests/calc_bin/salida.txt && echo "calc_bin: OK"
	@bash tests/run_cpp2py.sh
	@bash tests/run_py2cpp.sh

clean:
	rm -f $(PROGS) *.tab.c *.tab.h *.lex.c *.tab.cpp *.tab.hpp *.lex.cpp *.output tests/*/salida.txt
	rm -rf tests/*/salida

.PHONY: all test clean
