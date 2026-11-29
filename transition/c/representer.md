# How Rosetta differs from the original C representer

C had no representer of its own, so it used Basic, the token-based representation.
These are the C-specific changes from Basic:

- **The names defined by the solution no longer matter.** These are its functions, variables, parameters, types, `struct` and `enum` tags, fields, enumerators, macros and labels. A name not defined by the solution, such as `strlen`, keeps its name. For example, `int add(int x)` with `int total = x + 1; return total;`, and `int plus(int y)` with `int sum = y + 1; return sum;`, used to get different representations, and now generate the same representation.
- **Line breaks and indentation no longer matter.** For example, `int f(void) { return 1; }` on one line and the same function on three lines now generate the same representation.
- **An integer that fits in an `int` and has no suffix is written as its value, and so is a decimal without a suffix.** For example, `return 037;` and `return 31;` now generate the same representation. A number with a suffix keeps its spelling, so `return 1u;` and `return 1;` still get different representations. The compiler reads both as the same value.
- **Strings written next to each other and the joined string are the same.** For example, `return "a" "b";` and `return "ab";` now generate the same representation. The compiler joins them into one string before the program runs.
- **The brackets around an assignment used as a condition, and around the operand of `sizeof`, no longer matter.** For example, `if ((a = b))` and `if (a = b)` now generate the same representation. These brackets only group, so the compiler reads the code the same either way.
- **A trailing comma after the last item no longer matters.** For example, `int x[] = {1, 2,};` and `int x[] = {1, 2};` now generate the same representation. The compiler ignores it.

Preprocessor lines other than `#include` stay the same as in Basic, including include guards and `#pragma once`. The body of a `#define` stays as its text, so the names inside it keep their names. For example, `#define SQ(x) ((x) * (x))` and `#define SQ(y) ((y) * (y))` still get different representations.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

The C compiler reads each of these pairs as the same program, so Rosetta gives them one representation.

- The spelling of an integer that fits in an int and has no suffix: `0x1F` → `31`, `017` → `15`, `0b101` → `5` and `1'000` → `1000`.
- The spelling of a decimal without a suffix: `1.50` → `1.5`, and `1e3` → `1000.0`.
- An escape in a string and the character it stands for: `"a\x41"` → `"aA"`, `"\101"` → `"A"`, `"\'"` → `"'"` and `"\u00e9"` → `"é"`.
- Strings written next to each other and the joined string: `"a" "b"` → `"ab"`.
- Brackets that only group: `(a * b) + 1` → `a * b + 1`, `if ((a = b))` → `if (a = b)`, and `sizeof(a)` → `sizeof a`.
- A trailing comma after the last item: `{1, 2,}` → `{1, 2}`, and `enum e { A, B, }` → `enum e { A, B }`.
