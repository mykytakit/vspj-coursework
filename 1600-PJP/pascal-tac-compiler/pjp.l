%{
#include "pjp.tab.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>

/* Shared with parser (defined in pjp.y): set on any lexical/syntactic error
   so main() prints "Analyza ukoncena syntaktickou chybou." */
extern int parse_error;

/* Convert string to uppercase in-place */
static void to_upper(char *s) {
    for (; *s; s++) *s = toupper((unsigned char)*s);
}
%}

%option noyywrap
%option yylineno

/* Identifier: starts with letter, followed by letters/digits, max 10 chars */
ID      [A-Za-z][A-Za-z0-9]*
/* Number: digits only, max 10 chars */
NUM     [0-9]+

%%

[ \t\r\n]+          { /* skip whitespace */ }

"{"[^}]*"}"         { /* skip { } comments */ }
"(*"                {
                        /* skip (* *) comments */
                        int c1, c2;
                        c1 = input();
                        while (1) {
                            /* Flex >= 2.6.3 returns 0 at end of file, older versions EOF */
                            if (c1 == 0 || c1 == EOF) {
                                fprintf(stderr, "Error: unclosed comment at line %d\n", yylineno);
                                parse_error = 1;
                                yyterminate();
                            }
                            c2 = input();
                            if (c1 == '*' && c2 == ')') break;
                            c1 = c2;
                        }
                    }

"program"           { return PROGRAM; }
"var"               { return VAR; }
[iI][nN][tT][eE][gG][eE][rR]   { return INTEGER; }
[cC][hH][aA][rR]                { return CHAR_TYPE; }
"begin"             { return BEGIN_TOK; }
"end"               { return END_TOK; }
"if"                { return IF; }
"then"              { return THEN; }
"else"              { return ELSE; }
"while"             { return WHILE; }
"do"                { return DO; }
[dD][iI][vV]        { return DIV_OPERATOR; }
[mM][oO][dD]        { return MOD_OPERATOR; }
[oO][rR]            { return NEBO_OPERATOR; }
[aA][nN][dD]        { return AND_OPERATOR; }
[nN][oO][tT]        { return NOT_OPERATOR; }

":="                { return PRIRAZOVACI_OPERATOR; }
"<>"                { return NE_OP; }
"<="                { return LE_OP; }
">="                { return GE_OP; }
"<"                 { return '<'; }
">"                 { return '>'; }
"="                 { return '='; }
"+"                 { return '+'; }
"-"                 { return '-'; }
"*"                 { return '*'; }
"/"                 { return '/'; }

"."                 { return '.'; }
","                 { return ','; }
";"                 { return ';'; }
":"                 { return ':'; }
"("                 { return '('; }
")"                 { return ')'; }

{NUM} {
    /* Check max length 10 */
    if (strlen(yytext) > 10) {
        fprintf(stderr, "Error: number too long at line %d: %s\n", yylineno, yytext);
        parse_error = 1;
        yyterminate();
    }
    yylval.ival = atoi(yytext);
    return NUM;
}

"#"{NUM} {
    /* ASCII character constant: #80 -> char with ASCII 80 */
    int ascii = atoi(yytext + 1);
    yylval.cval = (char)ascii;
    return ZNAKOVA_KONSTANTA;
}

"'"."'" {
    /* Single character constant: 'P' */
    yylval.cval = yytext[1];
    return ZNAKOVA_KONSTANTA;
}

{ID} {
    /* Keywords must be all-uppercase already; identifiers get uppercased */
    char buf[16];
    strncpy(buf, yytext, 10);
    buf[10] = '\0'; /* max 10 chars */
    to_upper(buf);
    yylval.sval = strdup(buf);
    return ID;
}

. {
    fprintf(stderr, "Error: unexpected character '%s' at line %d\n", yytext, yylineno);
    parse_error = 1;
    yyterminate();
}

%%
