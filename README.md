# Calculator Language Scanner & Parser

A C interpreter for the simple calculator language (Chapter 2, Slides 36–37) built with **FLEX** and **Bison**. It supports variable assignments, runtime input/output (`read` and `write`), floating-point arithmetic with operator precedence, a symbol table for variable storage, and syntax/runtime error reporting.

## Files

- `lexer.l` — FLEX scanner definition
- `parser.y` — Bison grammar, symbol table, interpreter actions, and `main`

## Prerequisites

- `flex`
- `bison`
- `gcc`

## Build

Generate the C scanner and parser files, then compile:

```bash
bison -d parser.y
flex lexer.l
gcc lex.yy.c parser.tab.c -o calc
```

## Made by:
1. Hassan Saeed Hersi
2. Abdulaziz Al Somali
3. Youssif Abudeeb
4. Turki Alqahtani 
5. Yaseen Waqar
