# 01 – LLM comparison and prompt engineering

**Done:** February 2026 · **Tech:** LMArena, Gemini 3 Pro, Claude, Grok, GPT-5.1, MATLAB

An introduction to working with large language models as a developer: how to compare them fairly, and how to write a prompt precise enough to get reliable, testable code.

## llm-arena/
A blind side-by-side comparison of models on the same coding task. The task was a MATLAB function, and I evaluated each answer by running it.

- **Arena (blind):** I picked model A for its more efficient algorithm. It searched only for the needed prime and didn't generate all primes up to N. Model A turned out to be **Gemini 3 Pro** and model B **Claude Opus 4.6**.
- **Direct chat:** Claude Sonnet 4.6 and Grok 4.1 both produced correct, well-commented functions. Claude also wrote a test script, but both used the sieve of Eratosthenes, which costs more memory.
- **Takeaway:** some models optimize the specific solution, while others deliver a fuller package (tests, docs). "Thinking" models answer later but more precisely.

The full write-up (in Czech) is in [llm-arena-comparison.pdf](llm-arena/llm-arena-comparison.pdf).

## prompt-to-code/
A structured prompt ([muj_prompt.txt](prompt-to-code/muj_prompt.txt)) that specifies input/output format, algorithm, comments, header with examples, edge cases and timing. With it, GPT-5.1 generated `prime_factors(N)` plus a test script.

```matlab
prime_factors(12)   % -> [2 2 3]
prime_factors(100)  % -> [2 2 5 5]
prime_factors(1)    % -> []
```

**Run:** in `prompt-to-code/`, run `test_prime_factors`. It checks the examples and edge cases (`N = 1`, primes, `N <= 0`) and times each one.
