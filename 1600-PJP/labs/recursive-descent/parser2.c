/*
 * parser2.c - Rekurzivni sestupovy analyzator pro Gramatiku 2
 *
 * Puvodni gramatika:
 *   S -> id=E
 *   E -> E+E | E*E | (E) | a | b
 *
 * Neni LL(1), protoze:
 *   - E je leve rekurzivni (E -> E+E, E -> E*E)
 *   - Gramatika je navic nejednoznacna (chybi priorita a asociativita)
 *
 * Ekvivalentni LL(1) gramatika (odstraneni leve rekurze + priorita):
 *   S  -> A = E
 *   A  -> [a-z]
 *   E  -> T E1
 *   E1 -> + T E1 | epsilon
 *   T  -> F T1
 *   T1 -> * F T1 | epsilon
 *   F  -> ( E ) | a | b
 *
 * Overeni LL(1):
 *   E1: FIRST(+TE1)={+}, FOLLOW(E1)={),$} => disjunktni
 *   T1: FIRST(*FT1)={*}, FOLLOW(T1)=FOLLOW(T)={+,),$} => disjunktni
 *   F:  FIRST((E))={(}, FIRST(a)={a}, FIRST(b)={b} => disjunktni
 *   => Gramatika je LL(1).
 */

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>

#define MAX_INPUT 1000

char input[MAX_INPUT];
int pos;
int token;
int error_flag = 0;
char error_nt[20] = "";

/* Nacte dalsi token ze vstupu */
void next_token(void) {
    token = input[pos];
    if (token == '\0' || token == '\n')
        token = 0;
    else
        pos++;
}

/* Porovna ocekavany terminal s aktualnim tokenem */
void match(int expected) {
    if (token == expected) {
        printf("terminal %c\n", expected);
        next_token();
    } else {
        error_flag = 1;
    }
}

/* Dopredne deklarace */
void E(void);
void E1(void);
void T(void);
void T1(void);
void F(void);

/* S -> A = E, kde A -> [a-z] */
void S(void) {
    printf("S -> A = E\n");
    if (islower(token)) {
        match(token);
        if (error_flag) { strcpy(error_nt, "S"); return; }
        if (token != '=') {
            error_flag = 1;
            strcpy(error_nt, "S");
            return;
        }
        match('=');
        if (error_flag) { strcpy(error_nt, "S"); return; }
        E();
        if (error_flag && error_nt[0] == '\0')
            strcpy(error_nt, "S");
    } else {
        error_flag = 1;
        strcpy(error_nt, "S");
    }
}

/* E -> T E1 */
void E(void) {
    if (error_flag) return;
    printf("E -> T E1\n");
    T();
    E1();
}

/* E1 -> + T E1 | epsilon */
void E1(void) {
    if (error_flag) return;
    if (token == '+') {
        printf("E1 -> +T E1\n");
        match('+');
        T();
        E1();
    } else {
        printf("E1 -> <epsilon>\n");
    }
}

/* T -> F T1 */
void T(void) {
    if (error_flag) return;
    printf("T -> F T1\n");
    F();
    T1();
}

/* T1 -> * F T1 | epsilon */
void T1(void) {
    if (error_flag) return;
    if (token == '*') {
        printf("T1 -> *F T1\n");
        match('*');
        F();
        T1();
    } else {
        printf("T1 -> <epsilon>\n");
    }
}

/* F -> ( E ) | a | b */
void F(void) {
    if (error_flag) return;
    if (token == '(') {
        printf("F -> ( E )\n");
        match('(');
        E();
        if (error_flag) return;
        if (token != ')') {
            error_flag = 1;
            strcpy(error_nt, "F");
            return;
        }
        match(')');
    } else if (token == 'a') {
        printf("F -> a\n");
        match('a');
    } else if (token == 'b') {
        printf("F -> b\n");
        match('b');
    } else {
        error_flag = 1;
        strcpy(error_nt, "F");
    }
}

int main(void) {
    printf("Grammar:\n");
    printf("S -> A=E\n");
    printf("A-> [a-z]\n");
    printf("E-> T E1\n");
    printf("T-> F T1\n");
    printf("E1-> + T E1 | epsilon\n");
    printf("T1-> * F T1 | epsilon\n");
    printf("F-> (E) | a | b\n");
    printf("\nZadejte vstupni retezec:\n");

    if (fgets(input, sizeof(input), stdin) == NULL) {
        printf("Chyba cteni vstupu.\n");
        return 1;
    }

    /* Odstraneni ukoncovaci \n */
    size_t len = strlen(input);
    if (len > 0 && input[len - 1] == '\n')
        input[len - 1] = '\0';

    printf("\n");
    pos = 0;
    next_token();
    S();

    if (!error_flag && token == 0) {
        printf("OK, aktualni vstup je generovan zadanou gramatikou.\n");
    } else {
        if (error_nt[0] != '\0')
            printf("Error v %s\n", error_nt);
        else
            printf("Syntakticka chyba.\n");
    }

    return 0;
}
