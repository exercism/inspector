# How Rosetta differs from the original GDScript representer

[suggestions.md](./suggestions.md) lists further changes for the maintainers to discuss.

These are the GDScript-specific changes:

- **Script-level names are renamed.** We now rename script-level variables and constants, classes, `class_name`, enums, enum values and signals. The original representer only renamed functions and the variables and parameters inside functions. For example, `const LIMIT = 1000` and `const MAX = 1000` used to get different representations, and now generate the same representation.
- **`&&`, `||` and `!` are the same as `and`, `or` and `not`**, because GDScript reads them the same way. For example, `return a && b` and `return a and b` used to get different representations, and now generate the same representation, and so do `return !x` and `return not x`.
- **A comma after the last item no longer matters.** For example, `return [msg, 1.5,]` and `return [msg, 1.5]` now generate the same representation, and so do `g(n, b,)` and `g(n, b)`.
- **An escaped quote is the same as the quote itself.** Every other escape stays as written. For example, `var msg = 'it\'s '` and `var msg = "it's "` now generate the same representation.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

GDScript's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
The original representer did the same for `;`, a backslash at the end of a line and `#region` lines, and kept the other syntactic sugar apart.

- Quote style: `'you'` → `"you"`, and `'''you'''` → `"""you"""`.
- An escaped quote and the quote itself: `'it\'s'` → `"it's"`.
- Number syntax: `1_000` → `1000`, `0x1F` → `31`, `0b11` → `3`, `1.50` → `1.5` and `1e3` → `1000.0`.
- Brackets that only group: `(a * b) + c` → `a * b + c`.
- A trailing comma after the last item: `[1, 2,]` → `[1, 2]`, `{"a": 1,}` → `{"a": 1}`, and `g(a, b,)` → `g(a, b)`.
- A `;` at the end of a statement: `var n = 1;` → `var n = 1`.
- Symbol and word operators: `a && b` → `a and b`, `a || b` → `a or b`, and `!a` → `not a`.
- Region markers and line continuations: `#region` and `#endregion` lines, and a backslash at the end of a line, make no difference.
