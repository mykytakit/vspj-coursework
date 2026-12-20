%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdarg.h>

/* ── TAC helpers ── */
static int temp_count  = 0;
static int label_count = 0;

static char *new_temp(void) {
    char *buf = malloc(16);
    sprintf(buf, "T%d", temp_count++);
    return buf;
}

static int new_label(void) {
    return ++label_count;
}

static void emit(const char *fmt, ...) {
    va_list ap;
    va_start(ap, fmt);
    vprintf(fmt, ap);
    va_end(ap);
    printf("\n");
}

/* ── Label stack (for nested if/while) ── */
#define STACK_MAX 256
static int label_stack[STACK_MAX];
static int label_sp = 0;

static void push_label(int l) { label_stack[label_sp++] = l; }
static int  pop_label(void)   { return label_stack[--label_sp]; }

/* ── Error handler ── */
void yyerror(const char *msg);
int yylex(void);
extern int yylineno;

/* ── Error flag for status reporting (visible from lexer via extern) ── */
int parse_error = 0;
%}

/* ── Value types ── */
%union {
    int   ival;
    char  cval;
    char *sval;
}

/* ── Tokens ── */
%token PROGRAM VAR INTEGER CHAR_TYPE BEGIN_TOK END_TOK
%token IF THEN ELSE WHILE DO
%token PRIRAZOVACI_OPERATOR
%token DIV_OPERATOR MOD_OPERATOR NEBO_OPERATOR AND_OPERATOR NOT_OPERATOR
%token NE_OP LE_OP GE_OP
%token <ival> NUM
%token <cval> ZNAKOVA_KONSTANTA
%token <sval> ID

/* ── Types for non-terminals ── */
%type <sval> vyraz jednoduchy_vyraz terminalni_vyraz faktor promenna

/* Resolve dangling else */
%right THEN ELSE

%%

/* ════════════════════════════════════════════════
   program
   ════════════════════════════════════════════════ */
program
    : PROGRAM ID '(' netypovany_seznam_identifikatoru ')' ';'
      deklarace slozeny_prikaz '.'
        { free($2); }
    ;

netypovany_seznam_identifikatoru
    : ID                                        { free($1); }
    | netypovany_seznam_identifikatoru ',' ID   { free($3); }
    ;

/* ── Declarations ── */
deklarace
    : deklarace VAR seznam_identifikatoru ';'
    | /* epsilon */
    ;

seznam_identifikatoru
    : ID typovany_seznam_identifikatoru   { free($1); }
    ;

typovany_seznam_identifikatoru
    : ',' ID typovany_seznam_identifikatoru  { free($2); }
    | ':' typ
    ;

typ
    : standardni_typ
    | /* epsilon */
    ;

standardni_typ
    : INTEGER
    | CHAR_TYPE
    ;

/* ── Compound statement ── */
slozeny_prikaz
    : BEGIN_TOK volitelne_prikazy END_TOK
    ;

volitelne_prikazy
    : seznam_prikazu
    | /* epsilon */
    ;

seznam_prikazu
    : prikaz
    | seznam_prikazu ';' prikaz
    ;

/* ════════════════════════════════════════════════
   Statements
   ════════════════════════════════════════════════ */
prikaz
    : promenna PRIRAZOVACI_OPERATOR vyraz
        {
            emit("%s = %s", $1, $3);
            free($1); free($3);
        }
    | slozeny_prikaz
    | if_stmt
    | while_stmt
    ;

/*
 * IF:
 *   if_head:  evaluates condition, pushes L_false, emits conditional jump
 *   else_cast: either emits ELSE branch (pushes L_end) or just pops L_false
 */
if_head
    : IF vyraz THEN
        {
            int L_false = new_label();
            push_label(L_false);
            emit("if not %s goto L%d", $2, L_false);
            free($2);
        }
    ;

if_stmt
    : if_head prikaz else_cast
    ;

else_cast
    : ELSE
        {
            /* end of THEN: unconditional jump past ELSE */
            int L_end = new_label();
            /* L_false is still on stack; get it without popping */
            int L_false = label_stack[label_sp - 1];
            push_label(L_end);   /* push L_end above L_false */
            emit("goto L%d", L_end);
            emit("L%d:", L_false);
        }
      prikaz
        {
            int L_end   = pop_label();
            int L_false = pop_label();
            (void)L_false;
            emit("L%d:", L_end);
        }
    | /* epsilon */ %prec THEN   /* same level as ELSE, %right => shift ELSE */
        {
            int L_false = pop_label();
            emit("L%d:", L_false);
        }
    ;

/*
 * WHILE:
 *   while_head: pushes L_start, emits label
 *   while_cond: evaluates condition, pushes L_end, emits conditional jump
 *   body, then goto L_start, then L_end
 */
while_head
    : WHILE
        {
            int L_start = new_label();
            push_label(L_start);
            emit("L%d:", L_start);
        }
    ;

while_cond
    : vyraz DO
        {
            int L_end = new_label();
            push_label(L_end);
            emit("if not %s goto L%d", $1, L_end);
            free($1);
        }
    ;

while_stmt
    : while_head while_cond prikaz
        {
            int L_end   = pop_label();
            int L_start = pop_label();
            emit("goto L%d", L_start);
            emit("L%d:", L_end);
        }
    ;

/* ════════════════════════════════════════════════
   Expressions
   ════════════════════════════════════════════════ */
promenna
    : ID   { $$ = $1; }
    ;

vyraz
    : jednoduchy_vyraz
        { $$ = $1; }
    | jednoduchy_vyraz '=' jednoduchy_vyraz
        {
            char *t = new_temp();
            emit("%s = %s == %s", t, $1, $3);
            free($1); free($3); $$ = t;
        }
    | jednoduchy_vyraz NE_OP jednoduchy_vyraz
        {
            char *t = new_temp();
            emit("%s = %s != %s", t, $1, $3);
            free($1); free($3); $$ = t;
        }
    | jednoduchy_vyraz '<' jednoduchy_vyraz
        {
            char *t = new_temp();
            emit("%s = %s < %s", t, $1, $3);
            free($1); free($3); $$ = t;
        }
    | jednoduchy_vyraz LE_OP jednoduchy_vyraz
        {
            char *t = new_temp();
            emit("%s = %s <= %s", t, $1, $3);
            free($1); free($3); $$ = t;
        }
    | jednoduchy_vyraz GE_OP jednoduchy_vyraz
        {
            char *t = new_temp();
            emit("%s = %s >= %s", t, $1, $3);
            free($1); free($3); $$ = t;
        }
    | jednoduchy_vyraz '>' jednoduchy_vyraz
        {
            char *t = new_temp();
            emit("%s = %s > %s", t, $1, $3);
            free($1); free($3); $$ = t;
        }
    ;

jednoduchy_vyraz
    : terminalni_vyraz
        { $$ = $1; }
    | jednoduchy_vyraz '+' terminalni_vyraz
        {
            char *t = new_temp();
            emit("%s = %s + %s", t, $1, $3);
            free($1); free($3); $$ = t;
        }
    | jednoduchy_vyraz '-' terminalni_vyraz
        {
            char *t = new_temp();
            emit("%s = %s - %s", t, $1, $3);
            free($1); free($3); $$ = t;
        }
    | jednoduchy_vyraz NEBO_OPERATOR terminalni_vyraz
        {
            char *t = new_temp();
            emit("%s = %s | %s", t, $1, $3);
            free($1); free($3); $$ = t;
        }
    ;

terminalni_vyraz
    : faktor
        { $$ = $1; }
    | terminalni_vyraz '*' faktor
        {
            char *t = new_temp();
            emit("%s = %s * %s", t, $1, $3);
            free($1); free($3); $$ = t;
        }
    | terminalni_vyraz '/' faktor
        {
            char *t = new_temp();
            emit("%s = %s / %s", t, $1, $3);
            free($1); free($3); $$ = t;
        }
    | terminalni_vyraz AND_OPERATOR faktor
        {
            char *t = new_temp();
            emit("%s = %s & %s", t, $1, $3);
            free($1); free($3); $$ = t;
        }
    | terminalni_vyraz DIV_OPERATOR faktor
        {
            char *t = new_temp();
            emit("%s = %s div %s", t, $1, $3);
            free($1); free($3); $$ = t;
        }
    | terminalni_vyraz MOD_OPERATOR faktor
        {
            char *t = new_temp();
            emit("%s = %s mod %s", t, $1, $3);
            free($1); free($3); $$ = t;
        }
    ;

faktor
    : ID
        { $$ = $1; }
    | NUM
        {
            char *t = new_temp();
            char buf[24];
            sprintf(buf, "%d", $1);
            emit("%s = %s", t, buf);
            $$ = t;
        }
    | ZNAKOVA_KONSTANTA
        {
            char *t = new_temp();
            emit("%s = '%c'", t, $1);
            $$ = t;
        }
    | '(' vyraz ')'
        { $$ = $2; }
    | '-' faktor
        {
            char *t = new_temp();
            emit("%s = -%s", t, $2);
            free($2); $$ = t;
        }
    | NOT_OPERATOR faktor
        {
            char *t = new_temp();
            emit("%s = !%s", t, $2);
            free($2); $$ = t;
        }
    ;

%%

void yyerror(const char *msg) {
    fprintf(stderr, "Syntax error at line %d: %s\n", yylineno, msg);
    parse_error = 1;
}

int main(int argc, char *argv[]) {
    if (argc < 2) {
        fprintf(stderr, "Pouziti: %s <jmeno zdrojoveho souboru>\n", argv[0]);
        return 1;
    }
    FILE *f = fopen(argv[1], "r");
    if (!f) {
        fprintf(stderr, "Error: cannot open file '%s'\n", argv[1]);
        return 1;
    }
    extern FILE *yyin;
    yyin = f;

    /* Status messages go to stderr so TAC output on stdout stays clean
       and can be redirected to a file independently. */
    fprintf(stderr, "Zacinam analyzu.\n");

    int result = yyparse();
    fclose(f);

    /* Print analysis result */
    if (parse_error || result != 0) {
        fprintf(stderr, "Analyza ukoncena syntaktickou chybou.\n");
        return 1;
    } else {
        fprintf(stderr, "Analyza ukoncena korektne, syntaxe programu je OK.\n");
        return 0;
    }
}
