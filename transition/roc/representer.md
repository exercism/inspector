# How Rosetta differs from the original Roc representer

Roc had no representer of its own, so it used Basic, the token-based representation.
These are the Roc-specific changes from Basic:

- **The names defined by the solution no longer matter.** These are values, functions, their parameters, the variables in patterns, mutable variables such as `$total`, types, the fields of records, the tags of tag unions and type variables. For example, `f = |a| a + 1` and `g = |b| b + 1` used to get different representations, and now generate the same representation.
- **Line breaks, indentation, documentation comments and commas no longer matter.** For example, `[1, 2,]` and `[1, 2]` now generate the same representation.
- **Brackets around an operator expression stay**, because the grammar writes `a + b * c` as one flat list. For example, `(a + b) * c` and `a + b * c` still get different representations. Other brackets that only group make no difference, so `g((x))` and `g(x)` now generate the same representation.
- **A string is written as its value, and a character stays apart from a string.** Its `\n`, `\t`, `\r`, `\\`, `\"`, `\'`, `\${` and `\u(...)` escapes are read, so `"\u(41)"` and `"A"` now generate the same representation. Any other escape stays as it is written. An interpolation keeps its code, and a multiline string keeps its own form, with its lines joined by line breaks. A character such as `'a'` keeps its quotes, so `'a'` and `"a"` stay apart, because Roc reads `'a'` as a number (its code point).
- **A number is written as its value, and a number with a type keeps its text.** For example, `0x1F` and `31` now generate the same representation, and so do `(-5)` and `-5`. `1` and `1.0` stay apart, because Roc reads `1.0` as a fraction, and a number with a type, such as `5.U8`, keeps its text.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

Roc's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic kept each of them as written.

- An escape and the character it stands for: `"\u(41)"` → `"A"`, and `"a\tb"` → `"a	b"`, with a real tab.
- Number syntax: `0x1F` → `31`, `0b11` → `3`, `0o17` → `15`, `1_000` → `1000`, `1.50` → `1.5`, `1e3` → `1000.0` and `(-5)` → `-5`.
- Brackets that only group: `g((x))` → `g(x)`, and `|x| (x + 1)` → `|x| x + 1`.
- A trailing comma after the last item: `[1, 2,]` → `[1, 2]`, and `g(x, 1,)` → `g(x, 1)`.
