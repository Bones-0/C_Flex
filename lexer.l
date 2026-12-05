%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "parser.tab.h"

extern int yylineno;
%}

%option noyywrap yylineno

%%

[ \t\r\n]+              ; /* skip whitespace including newlines */
"//".*                  ; /* skip single-line // comments */
"/*"([^*]|\*+[^*/])*\*+"/" ; /* skip block comments */

":="                    { return ASSIGN; }
"+"                     { return PLUS; }
"-"                     { return MINUS; }
"*"                     { return TIMES; }
"/"                     { return DIV; }
"("                     { return LPAREN; }
")"                     { return RPAREN; }

"read"                  { return READ; }
"write"                 { return WRITE; }

[a-zA-Z][a-zA-Z0-9]*    {
                            yylval.id = strdup(yytext);
                            if (!yylval.id) {
                                fprintf(stderr, "Memory allocation error on line %d\n", yylineno);
                                exit(1);
                            }
                            return ID;
                        }

[0-9]+(\.[0-9]+)?|\.[0-9]+ {
                            yylval.num = atof(yytext);
                            return NUMBER;
                        }

.                       {
                            fprintf(stderr, "Lexical error (line %d): unexpected character '%s'\n", yylineno, yytext);
                            return INVALID;
                        }

%%
