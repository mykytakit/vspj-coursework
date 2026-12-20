# Recursive descent parsers

> Course lab, completed from partly finished templates provided by the teacher.

Two parsers without a parser generator, with one function per nonterminal. Neither original grammar was LL(1), so both had to be rewritten first. The reasoning is in the comment at the top of each file.

| File | Original grammar | Problem | Fix |
|---|---|---|---|
| `parser1.l` | `S → AB`, `A → ad \| abAc \| aBc`, `B → fA \| f` | Alternatives start with the same symbol | Left factoring |
| `parser2.c` | `S → id=E`, `E → E+E \| E*E \| (E) \| a \| b` | Left recursion and ambiguity | Left recursion removed, operator precedence added |

`parser1` uses Flex for the tokens. `parser2` is plain C.

## How to run

```bash
make
printf 'abafccf' | ./parser1
echo 'a=(b*(a+a))' | ./parser2
```

Both print the rules they apply and then whether the input belongs to the language.
