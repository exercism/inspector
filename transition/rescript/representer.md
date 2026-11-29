# How Rosetta differs from the original ReScript representer

ReScript had no representer of its own, so it used Basic, the token-based representation.
These are the ReScript-specific changes from Basic:

- **The names defined by the solution no longer matter.** These are values and functions, their parameters and labels, the variables in patterns and `for` loops, types, type variables, abstract types, variant constructors, exceptions, record fields, polymorphic variants declared in a type, modules, functor parameters and externals. A name the solution doesn't define keeps its name, such as `Array.map` or `Some`. For example, `let f = (a, b) => a + b` and `let g = (x, y) => x + y` used to get different representations, and now generate the same representation.
- **`open` and `open!` count as imports, and `include` stays**, because `include` copies a module's code into the solution. For example, `open Belt` followed by `let x = 1` now generates the same representation as `let x = 1` on its own, but `include Belt` followed by the same line doesn't.
- **Line breaks and `;` no longer matter.** For example, `let x = 1;` and `let x = 1` now generate the same representation.
- **Brackets around a function's one parameter, and braces around one expression, no longer matter.** For example, `x => x` and `(x) => x` now generate the same representation, and so do `x => { x + 1 }` and `x => x + 1`, and `| A => { 1 }` and `| A => 1`.
- **A punned record field or label is the same as the one written in full.** For example, `{x, y}` and `{x: x, y: y}` now generate the same representation, in records and record patterns, and so do `f(~x)` and `f(~x=x)`.
- **A guard written with `when` is the same as one written with `if`.** For example, `| n when n > 1 => 1` and `| n if n > 1 => 1` now generate the same representation.
- **A string is written as its value, and template strings stay apart.** Its `\n`, `\t`, `\r`, `\b`, `\\`, `\"` and `\'` escapes are read, so `"a\tb"` and a string holding a real tab now generate the same representation. Any other escape stays as it is written. A template string such as `` `hi` `` stays apart from `"hi"`, because ReScript's parser marks it as different, and a character stays apart from a string.
- **A number is written as its value, and a BigInt keeps its text.** For example, `0xFF` and `255` now generate the same representation, and so do `1.` and `1.0`. An integer stays apart from a float, and a BigInt such as `10n` keeps its text.
- **Only `.res` files count.** We ignore any `.resi` interface file. An interface file only lists what the `.res` file defines, so it says nothing about the approach.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

ReScript's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic kept each of them as written.

- An escape and the character it stands for: `"a\tb"` → `"a	b"`, with a real tab.
- Number syntax: `1_000` → `1000`, `0xFF` → `255`, `1.` → `1.0`, `1.50` → `1.5` and `1e3` → `1000.0`.
- Brackets that only group: `(n * (n + 1)) / 2` → `n * (n + 1) / 2`, and `switch (x)` → `switch x`.
- Brackets around a function's one parameter: `x => x` → `(x) => x`.
- Braces around one expression: `x => { x + 1 }` → `x => x + 1`, and `| 1 => { 2 }` → `| 1 => 2`.
- A punned record field or label: `{x, y}` → `{x: x, y: y}`, `| {x} => x` → `| {x: x} => x`, and `f(~x)` → `f(~x=x)`.
- The keyword of a guard: `| n when n > 1 =>` → `| n if n > 1 =>`.
- A trailing comma after the last item: `[1, 2,]` → `[1, 2]`, and `f(a, b,)` → `f(a, b)`.
- A `;` at the end of a statement: `let x = 1;` → `let x = 1`.
