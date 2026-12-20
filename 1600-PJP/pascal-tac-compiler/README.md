# Pascal-like language → three-address code

**Semester project, summer 2025/26** · **Tech:** C, Flex, Bison, Make

A compiler front end for a small Pascal-like language. It checks the syntax and generates **three-address code (TAC)**, a simple intermediate form where each instruction does one operation.

## Example

<table>
<tr><th>Input</th><th>Output</th></tr>
<tr><td valign="top">

```pascal
program Sample(IN,OUT);
var
  I, SUM : integer;
begin
  I := 1;
  SUM := 0;
  while I <= 10 do
  begin
    SUM := SUM + I;
    I := I + 1
  end
end.
```

</td><td valign="top">

```
T0 = 1
I = T0
T1 = 0
SUM = T1
L1:
T2 = 10
T3 = I <= T2
if not T3 goto L2
T4 = SUM + I
SUM = T4
T5 = 1
T6 = I + T5
I = T6
goto L1
L2:
```

</td></tr>
</table>

## How it works

1. **Lexer** ([pjp.l](pjp.l)): turns the source into tokens, skips `{ }` and `(* *)` comments, and converts identifiers to uppercase.
2. **Parser** ([pjp.y](pjp.y)): an LALR(1) grammar for declarations, assignments, `if`/`else`, `while`, nested blocks and expressions with operator precedence.
3. **Code generation:** happens directly in the grammar actions, in a single pass without a syntax tree. Each operation gets a new temporary (`T0`, `T1`, …), and a stack of labels handles nested `if` and `while`.

An `else` always belongs to the nearest `if`. This is set with `%right THEN ELSE` and `%prec THEN`, so Bison reports no conflicts.

## How to run

Needs `flex`, `bison`, `gcc` and `make` (Linux or WSL).

```bash
make
./pjp.exe tests/RP3_OK.pjp                  # print the code
./pjp.exe tests/RP3_OK.pjp > program.tac    # save only the code
make test                                   # run all tests
```

The code goes to stdout and messages go to stderr. The exit code is 0 for a valid program and 1 for an error.

## Tests

There are 12 programs in [tests/](tests/). `make test` compares the results with [tests/expected/](tests/expected/).

| Test | Valid program (`_OK`) | Invalid program (`_ERR`) |
|---|---|---|
| RP1 | Arithmetic | Missing semicolon |
| RP2 | Logical and relational operators | Missing `then` |
| RP3 | Two `while` loops | Missing `do` |
| RP4 | `if`/`else`, character constants | `=` instead of `:=` |
| RP5 | `if` nested in `while`, unary operators | Missing `end` |
| RP6 | Dangling `else` | Comment that is never closed |

## Limitations

- **There is no symbol table or type checking.** Declarations are only checked for syntax, so undeclared variables and wrong types aren't reported.
- It stops at the first syntax error. Code generated before the error has already been printed.
- The generated code isn't optimized.
- Identifiers longer than 10 characters are cut to 10, the limit set by the assignment.

## Changes since submission

I fixed an endless loop on unclosed `(* *)` comments, removed the last Bison conflict, and added the RP6 tests and automatic checking of results.
