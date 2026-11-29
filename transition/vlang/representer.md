# How Rosetta differs from the original V representer

V had no representer of its own, so it used Basic, the token-based representation.
These are the V-specific changes from Basic:

- **The names defined by the solution no longer matter.** These are functions and methods, their receivers and parameters, generic types, variables defined with `:=` or in a `for` loop, short lambda parameters, constants, globals, labels, structs and their fields, enums and their values, type aliases and sum types, and interfaces and their methods. Names that the solution doesn't define keep their names, such as `println`, `it` and `strings.Builder`, and so does `_`. For example, `total := a + b` followed by `return total`, and `sum := a + b` followed by `return sum`, used to get different representations, and now generate the same representation.
- **Every `import` counts as an import**, including one with an alias (`import arrays as arr`) and one with a list of names (`import math { abs }`). For example, `import math` followed by a function, and the same function on its own, now generate the same representation.
- **Semicolons, trailing commas and line breaks no longer matter.** A line that starts with `.` continues the expression on the line before it, as V's parser reads it. For example, `xs.filter(it > 0)` with `.len` on the next line, and `xs.filter(it > 0).len` on one line, now generate the same representation.
- **Every string is written as its value.** Rosetta reads the escapes `\n`, `\t`, `\r`, `\a`, `\b`, `\f`, `\v`, `\\`, `\'`, `\"`, `\$`, `\xHH` (below 128), `\uXXXX` and three octal digits. Any other escape keeps its text. A raw string such as `r'a\n'` is the same as the string with the same value, and `'$name'` is the same as `'${name}'`. For example, `'\x41'` and `'A'` now generate the same representation. A `$` before anything other than a plain name, as in `'$a.b'`, keeps its text. A C string (`c'a'`) stays apart from a string, and a rune (`` `a` ``) keeps its text.
- **Every number is written as its value.** An integer that starts with `0`, such as `017`, is octal. An integer stays apart from a float. For example, `1_000_000_000` and `1000000000` now generate the same representation, and so do `0x1F` and `31`, and `1.50` and `1.5`.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

V's parser reads each of these pairs as the same program, so Rosetta gives them one representation.

- Quote style: `"you"` → `'you'`.
- A raw string and the same string with escapes: `r'a\n'` → `'a\\n'`.
- An escape in a string and the character it stands for: `'\x41'` → `'A'`.
- Braces around a name in a string: `'$name!'` → `'${name}!'`.
- Number syntax: `1_000` → `1000`, `0x1F` → `31`, `0o17` → `15`, `017` → `15`, `0b11` → `3` and `1.50` → `1.5`.
- Brackets that only group: `(a * b) + c` → `a * b + c`.
- A trailing comma after the last item: `[1, 2,]` → `[1, 2]`, `g(a, b,)` → `g(a, b)`, and `P{ x: 1, }` → `P{ x: 1 }`.
- A `;` between statements: `x := 1; return x` → the same statements on separate lines.
- A line that starts with `.`: `xs.filter(it > 0)` with `.len` on the next line → `xs.filter(it > 0).len`.
