CC       = gcc
CFLAGS   = -Wall -O2
CXX      = g++
CXXFLAGS = -Wall -O2 -std=c++17

PROGS = calc_bin calc_rom cpp2py py2cpp

all: $(PROGS)

# ---------- calc_bin (C) ----------
calc_bin: calc_bin.tab.c calc_bin.lex.c
	$(CC) $(CFLAGS) -o $@ $^

calc_bin.tab.c calc_bin.tab.h: calc_bin.y
	bison -d -v -o calc_bin.tab.c calc_bin.y

calc_bin.lex.c: calc_bin.l calc_bin.tab.h
	flex -o calc_bin.lex.c calc_bin.l

# ---------- calc_rom (C, fuentes en src/calc_rom) ----------
calc_rom: calc_rom.tab.c calc_rom.lex.c
	$(CC) $(CFLAGS) -I. -o $@ $^

calc_rom.tab.c calc_rom.tab.h: src/calc_rom/calc_rom.y
	bison -d -v -o calc_rom.tab.c src/calc_rom/calc_rom.y

calc_rom.lex.c: src/calc_rom/calc_rom.l calc_rom.tab.h
	flex -o calc_rom.lex.c src/calc_rom/calc_rom.l

# ---------- cpp2py (acciones en C++) ----------
cpp2py: cpp2py.tab.cpp cpp2py.lex.cpp
	$(CXX) $(CXXFLAGS) -o $@ $^

cpp2py.tab.cpp cpp2py.tab.hpp: cpp2py.y
	bison -d -v --report=state,solved -o cpp2py.tab.cpp cpp2py.y

cpp2py.lex.cpp: cpp2py.l cpp2py.tab.hpp
	flex -o cpp2py.lex.cpp cpp2py.l

# ---------- py2cpp (C, fuentes en src/py2cpp) ----------
py2cpp: py2cpp.tab.c py2cpp.lex.c
	$(CC) $(CFLAGS) -I. -o $@ $^

py2cpp.tab.c py2cpp.tab.h: src/py2cpp/py2cpp.y
	bison -d -v -o py2cpp.tab.c src/py2cpp/py2cpp.y

py2cpp.lex.c: src/py2cpp/py2cpp.l py2cpp.tab.h
	flex -o py2cpp.lex.c src/py2cpp/py2cpp.l

# ---------- pruebas ----------
test: all
	@./calc_bin < tests/calc_bin/entrada.txt > tests/calc_bin/salida.txt
	@diff -u tests/calc_bin/esperado.txt tests/calc_bin/salida.txt && echo "calc_bin: OK"
	@./calc_rom < tests/calc_rom/expresiones_rom.txt > tests/calc_rom/salida.txt
	@diff -u tests/calc_rom/expresiones_rom.esperado tests/calc_rom/salida.txt && echo "calc_rom: OK"
	@bash tests/run_cpp2py.sh
	@bash tests/run_py2cpp.sh

clean:
	rm -f $(PROGS) *.tab.c *.tab.h *.lex.c *.tab.cpp *.tab.hpp *.lex.cpp *.output tests/*/salida.txt
	rm -rf tests/*/salida

.PHONY: all test clean
