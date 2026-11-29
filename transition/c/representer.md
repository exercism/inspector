Rosetta replaces Basic, the token-based representation that C used before, because C had no representer of its own.
[The README](../README.md#representer) lists the differences that apply to every language.

- The names chosen by the student make no difference.
- Line breaks and indentation make no difference.
- Strings written next to each other share a representation with the joined string.
- A trailing comma after the last item makes no difference.

## Solutions that now share a representation

- The names defined by the solution make no difference. These are its functions, variables, parameters, types, `struct` and `enum` tags, fields, enumerators, macros and labels. A name not defined by the solution, such as `strlen`, keeps its name.
  `int add(int x)` with `int total = x + 1; return total;`, and `int plus(int y)` with `int sum = y + 1; return sum;`, were two representations. Now they're one.
- Line breaks and indentation make no difference.
  `int f(void) { return 1; }` on one line and the same function on three lines were two representations. Now they're one.
- An integer that fits in an `int` and has no suffix is written as its value, and so is a decimal without a suffix. A number with a suffix keeps its spelling.
  `return 037;` and `return 31;` were two representations. Now they're one. `return 1u;` and `return 1;` are still two.
- Strings written next to each other share a representation with the joined string.
  `return "a" "b";` and `return "ab";` were two representations. Now they're one.
- The brackets around an assignment used as a condition, and around the operand of `sizeof`, make no difference.
  `if ((a = b))` and `if (a = b)` were two representations. Now they're one.
- A trailing comma after the last item makes no difference.
  `int x[] = {1, 2,};` and `int x[] = {1, 2};` were two representations. Now they're one.

## What stays the same as Basic

- Preprocessor lines other than `#include` stay, including include guards and `#pragma once`. The body of a `#define` stays as its text, so the names inside it keep their names.
  `#define SQ(x) ((x) * (x))` and `#define SQ(y) ((y) * (y))` are still two representations.

## Spellings that share a representation

The C compiler reads each of these pairs as the same program, so Rosetta gives them one representation.

- The spelling of an integer that fits in an int and has no suffix: `0x1F` → `31`, `017` → `15`, `0b101` → `5` and `1'000` → `1000`.
- The spelling of a decimal without a suffix: `1.50` → `1.5`, and `1e3` → `1000.0`.
- An escape in a string and the character it stands for: `"a\x41"` → `"aA"`, `"\101"` → `"A"`, `"\'"` → `"'"` and `"é"` → `"é"`.
- Strings written next to each other and the joined string: `"a" "b"` → `"ab"`.
- Brackets that only group: `(a * b) + 1` → `a * b + 1`, `if ((a = b))` → `if (a = b)`, and `sizeof(a)` → `sizeof a`.
- A trailing comma after the last item: `{1, 2,}` → `{1, 2}`, and `enum e { A, B, }` → `enum e { A, B }`.
