# How Rosetta differs from the original AWK representer

AWK had no representer of its own, so it used Basic, the token-based representation.
These are the AWK-specific changes from Basic:

- **The names defined by the solution no longer matter.** These are functions and their parameters, and the variables and arrays that the solution assigns to, changes, subscripts, reads into with `getline`, deletes, loops over, or passes to a builtin that fills it, such as `split` or `gsub`. AWK's own variables, such as `NR`, `FS` and `PROCINFO`, keep their names, and so do the builtins and the functions loaded with `@load`, such as `ord`. For example, `{ total += $1 }` with `END { print total }`, and `{ sum += $1 }` with `END { print sum }`, used to get different representations, and now generate the same representation.
- **Line breaks and `;` no longer matter.** This covers the `;` between statements, a `;` after the last statement, an empty statement and a `\` at the end of a line. For example, `{ x = 1; print x; }` and the two statements on two lines without a `;` now generate the same representation. They only separate statements or join lines, so AWK runs the same code either way.
- **Braces around a single statement no longer matter, and nor do braces around a block inside a block.** For example, `if (x > 0) { print x }` and `if (x > 0) print x` now generate the same representation. So do `else { if (b) y = 1 }` and `else if (b) y = 1`. AWK runs the same statements either way.
- **Brackets around the arguments of `print` and `printf` no longer matter.** For example, `printf("%s", x)` and `printf "%s", x` now generate the same representation. AWK reads the arguments the same either way.
- **`func` and `function` are the same, and so are `length` and `length()`.** For example, `func f(x) { return x }` and `function f(x) { return x }` now generate the same representation. `func` is gawk's syntactic sugar for `function`, and `length` without brackets means `length()`.
- **Every number is written as its value**, because AWK stores every number as a float. For example, `x = 1.0` and `x = 1` now generate the same representation, and so do `x = 011` and `x = 9`.
- **Every `@include` and `@load` counts as an import.** For example, `@include "lib.awk"` followed by `{ print 1 }`, and `{ print 1 }` on its own, now generate the same representation. An `@namespace` stays, because it changes the names defined by the file.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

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
- Number syntax: `0x1F` → `31`, `011` → `9`, `1.50` → `1.5`, `1.0` → `1` and `1e3` → `1000`.
- An escape and the character it stands for: `"a\tb"` → the same string written with a real tab.
