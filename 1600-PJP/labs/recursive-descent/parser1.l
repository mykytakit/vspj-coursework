%{
/*
 * parser1.l - Rekurzivni sestupovy analyzator pro Gramatiku 1
 *
 * Puvodni gramatika:
 *   S  -> AB
 *   A  -> ad | abAc | aBc
 *   B  -> fA | f
 *
 * Neni LL(1), protoze:
 *   - FIRST(ad) = FIRST(abAc) = FIRST(aBc) = {a}  =>  konflikty v A
 *   - FIRST(fA) = FIRST(f) = {f}                    =>  konflikty v B
 *
 * LL(1) tvar po leve faktorizaci:
 *   S  -> AB
 *   A  -> aA'
 *   A' -> d | bAc | Bc
 *   B  -> fB'
 *   B' -> A | epsilon
 *
 * Overeni LL(1):
 *   A': FIRST(d)={d}, FIRST(bAc)={b}, FIRST(Bc)=FIRST(B)={f} => disjunktni
 *   B': FIRST(A)={a}, FOLLOW(B')=FOLLOW(B)={$,c}              => disjunktni
 *   => Gramatika je LL(1).
 */

#include <stdio.h>
#include <stdlib.h>

int yylex(void);

int token;
int error_flag = 0;

void S(void);
void A(void);
void Aprime(void);
void B(void);
void Bprime(void);

void match(int expected) {
    if (token == expected) {
        token = yylex();
    } else {
        error_flag = 1;
    }
}

%}

%option noyywrap nounput noinput

%%
[a-z]   { return yytext[0]; }
\n      { /* ignore newlines */ }
.       { return yytext[0]; }
%%

void S(void) {
    if (error_flag) return;
    printf("S -> AB\n");
    A();
    B();
}

void A(void) {
    if (error_flag) return;
    printf("A -> aA'\n");
    match('a');
    Aprime();
}

void Aprime(void) {
    if (error_flag) return;
    if (token == 'd') {
        printf("A' -> d\n");
        match('d');
    } else if (token == 'b') {
        printf("A' -> bAc\n");
        match('b');
        A();
        if (error_flag) return;
        match('c');
    } else if (token == 'f') {
        printf("A' -> Bc\n");
        B();
        if (error_flag) return;
        match('c');
    } else {
        error_flag = 1;
    }
}

void B(void) {
    if (error_flag) return;
    printf("B -> fB'\n");
    match('f');
    Bprime();
}

void Bprime(void) {
    if (error_flag) return;
    if (token == 'a') {
        printf("B' -> A\n");
        A();
    } else {
        printf("B' -> epsilon\n");
    }
}

int main(void) {
    token = yylex();
    S();
    if (!error_flag && token == 0) {
        printf("Correct recursive descent derivation\n");
    } else {
        printf("Incorrect recursive descent derivation\n");
    }
    return 0;
}
