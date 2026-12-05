%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define MAX_VARS 256

typedef struct {
    char *name;
    double value;
    int initialized;
} VarEntry;

static VarEntry symtab[MAX_VARS];
static int var_count = 0;
static int syntax_errors = 0;

extern int yylineno;
extern char *yytext;
int yylex(void);
void yyerror(const char *s);

static int find_var(const char *name) {
    for (int i = 0; i < var_count; i++) {
        if (strcmp(symtab[i].name, name) == 0) {
            return i;
        }
    }
    return -1;
}

static void set_var(const char *name, double val) {
    int idx = find_var(name);
    if (idx != -1) {
        symtab[idx].value = val;
        symtab[idx].initialized = 1;
        return;
    }
    if (var_count >= MAX_VARS) {
        fprintf(stderr, "Runtime error (line %d): symbol table capacity (%d) exceeded\n", yylineno, MAX_VARS);
        exit(1);
    }
    symtab[var_count].name = strdup(name);
    if (!symtab[var_count].name) {
        fprintf(stderr, "Memory allocation error\n");
        exit(1);
    }
    symtab[var_count].value = val;
    symtab[var_count].initialized = 1;
    var_count++;
}

static double get_var(const char *name) {
    int idx = find_var(name);
    if (idx == -1 || !symtab[idx].initialized) {
        fprintf(stderr, "Semantic error (line %d): variable '%s' used before assignment or 'read'; defaulting to 0\n", yylineno, name);
        return 0.0;
    }
    return symtab[idx].value;
}

static void read_var(const char *name) {
    double val = 0.0;
    printf("read %s: ", name);
    fflush(stdout);
    if (scanf("%lf", &val) != 1) {
        fprintf(stderr, "Runtime input error (line %d): expected a number for '%s'\n", yylineno, name);
        int ch;
        while ((ch = getchar()) != EOF && ch != '\n') {}
        val = 0.0;
    }
    set_var(name, val);
}
%}

%define parse.error verbose

%union {
    double num;
    char *id;
}

%token <id> ID
%token <num> NUMBER
%token READ WRITE ASSIGN PLUS MINUS TIMES DIV LPAREN RPAREN INVALID

%type <num> expr term factor

%left PLUS MINUS
%left TIMES DIV
%nonassoc UMINUS

%%

program:
    stmt_list
  ;

stmt_list:
    /* empty */
  | stmt_list stmt
  | stmt_list error {
        yyerrok;
    }
  ;

stmt:
    ID ASSIGN expr {
        set_var($1, $3);
        free($1);
    }
  | READ ID {
        read_var($2);
        free($2);
    }
  | WRITE expr {
        printf("%g\n", $2);
    }
  ;

expr:
    expr PLUS term {
        $$ = $1 + $3;
    }
  | expr MINUS term {
        $$ = $1 - $3;
    }
  | term {
        $$ = $1;
    }
  ;

term:
    term TIMES factor {
        $$ = $1 * $3;
    }
  | term DIV factor {
        if ($3 == 0.0) {
            fprintf(stderr, "Runtime error (line %d): division by zero\n", yylineno);
            $$ = 0.0;
        } else {
            $$ = $1 / $3;
        }
    }
  | factor {
        $$ = $1;
    }
  ;

factor:
    LPAREN expr RPAREN {
        $$ = $2;
    }
  | MINUS factor %prec UMINUS {
        $$ = -$2;
    }
  | ID {
        $$ = get_var($1);
        free($1);
    }
  | NUMBER {
        $$ = $1;
    }
  ;

%%

void yyerror(const char *s) {
    syntax_errors++;
    const char *tok = (yytext && yytext[0] != '\0') ? yytext : "EOF";
    fprintf(stderr, "Syntax error on line %d at token '%s': %s\n", yylineno, tok, s);
}

int main(int argc, char **argv) {
    if (argc > 1) {
        FILE *fp = fopen(argv[1], "r");
        if (!fp) {
            perror("Failed to open input file");
            return 1;
        }
        extern FILE *yyin;
        yyin = fp;
    }

    int status = yyparse();

    for (int i = 0; i < var_count; i++) {
        free(symtab[i].name);
    }

    if (syntax_errors > 0) {
        fprintf(stderr, "Parsing finished with %d syntax error(s).\n", syntax_errors);
    }

    return (status == 0 && syntax_errors == 0) ? 0 : 1;
}
