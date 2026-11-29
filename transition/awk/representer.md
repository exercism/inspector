Rosetta replaces Basic, the token-based representation that AWK used before, because AWK had no representer of its own.
[The README](../README.md#representer) lists the differences that apply to every language.

- The names of functions, parameters, variables and arrays chosen by the student make no difference.
- Line breaks, `;` and braces around a single statement make no difference.
- `print(...)`, `printf(...)`, `func` and `length` share a representation with their other spellings.
- Every number is written as its value, so `1.0` and `1` share a representation.

## Solutions that now share a representation

- The names defined by the solution make no difference. These are functions and their parameters, and the variables and arrays that the solution assigns to, changes, subscripts, reads into with `getline`, deletes, loops over, or passes to a builtin that fills it, such as `split` or `gsub`. AWK's own variables, such as `NR`, `FS` and `PROCINFO`, keep their names, and so do the builtins and the functions loaded with `@load`, such as `ord`.
  `{ total += $1 }` with `END { print total }`, and `{ sum += $1 }` with `END { print sum }`, were two representations. Now they're one.
- Line breaks, the `;` between statements, a `;` after the last statement, an empty statement and a `\` at the end of a line make no difference.
  `{ x = 1; print x; }` and the two statements on two lines without a `;` were two representations. Now they're one.
- Braces around a single statement make no difference, and nor do braces around a block inside a block.
  `if (x > 0) { print x }` and `if (x > 0) print x` were two representations. Now they're one.
  `else { if (b) y = 1 }` and `else if (b) y = 1` were two representations. Now they're one.
- Brackets around the arguments of `print` and `printf` make no difference.
  `printf("%s", x)` and `printf "%s", x` were two representations. Now they're one.
- `func` shares a representation with `function`, and `length` with `length()`.
  `func f(x) { return x }` and `function f(x) { return x }` were two representations. Now they're one.
- AWK stores every number as a float, so each number is written as its value.
  `x = 1.0` and `x = 1` were two representations. Now they're one. So were `x = 011` and `x = 9`.
- Every `@include` and `@load` counts as an import. An `@namespace` stays, because it changes the names defined by the file.
  `@include "lib.awk"` followed by `{ print 1 }`, and `{ print 1 }` on its own, were two representations. Now they're one.

## Spellings that share a representation

AWK's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
A regular expression keeps its text, and stays apart from a string with the same text, so `/ab/` and `"ab"` are still two representations.

- Braces around a single statement: `if (x > 0) { print x }` → `if (x > 0) print x`, and the same for `else`, `for` and `while`.
- Braces around a block inside a block: `{ x = 1; { y = 2 } }` → `{ x = 1; y = 2 }`.
- A `;` after the last statement: `{ x = 1; print x; }` → `{ x = 1; print x }`.
- A `;` and a line break between statements: `x = 1; print x` → `x = 1` and `print x` on two lines.
- An empty statement: `x = 1;; print x` → `x = 1; print x`.
- A `\` at the end of a line: `x = 1 + \` and `2` on the next line → `x = 1 + 2`.
- Brackets around the arguments of `print` and `printf`: `printf("%s", x)` → `printf "%s", x`, and `print(a, b)` → `print a, b`.
- `length` without brackets: `length` → `length()`.
- `func` and `function`: `func f(x) { return x }` → `function f(x) { return x }`.
- Brackets that only group: `(a * b) + c` → `a * b + c`.
- Number spelling: `0x1F` → `31`, `011` → `9`, `1.50` → `1.5`, `1.0` → `1` and `1e3` → `1000`.
- An escape and the character it stands for: `"a\tb"` → the same string written with a real tab.
