Rosetta replaces `exercism/gdscript-representer` for GDScript.
[The README](../README.md#representer) lists the differences that apply to every language.
[suggestions.md](./suggestions.md) lists further changes for the maintainers to discuss.

- The names of script-level variables, constants, classes, enums, enum values and signals are renamed.
- Number spellings such as `1_000` and `1000` make no difference.
- Single and double quotes make no difference.
- `&&`, `||` and `!` share a representation with `and`, `or` and `not`.
- A comma after the last item makes no difference.

## Solutions that now share a representation

- Rosetta renames script-level variables and constants, classes, `class_name`, enums, enum values and signals. The old representer only renamed functions and the variables and parameters inside functions.
  `const LIMIT = 1000` and `const MAX = 1000` were two representations. Now they're one.
- Each number is written as its value.
  `const LIMIT = 1_000` and `const LIMIT = 1000` were two representations, and so were `0x1F` and `31`. Now each pair is one.
- Single and double quotes make no difference, and nor does an escaped quote. Every other escape keeps its spelling.
  `var msg = 'it\'s '` and `var msg = "it's "` were two representations. Now they're one.
- GDScript reads `&&`, `||` and `!` the same as `and`, `or` and `not`, so they share a representation.
  `return year % 4 == 0 && y` and `return year % 4 == 0 and y` were two representations, and so were `return !x` and `return not x`. Now each pair is one.
- A comma after the last item makes no difference.
  `return [msg, 1.5,]` and `return [msg, 1.5]` were two representations, and so were `g(n, b,)` and `g(n, b)`. Now each pair is one.

## Spellings that share a representation

GDScript's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
The old representer did the same for `;`, a backslash at the end of a line and `#region` lines, and for the other pairs kept each spelling apart.

- Quote style: `'you'` → `"you"`, and `'''you'''` → `"""you"""`.
- An escaped quote and the quote itself: `'it\'s'` → `"it's"`.
- Number spelling: `1_000` → `1000`, `0x1F` → `31`, `0b11` → `3`, `1.50` → `1.5` and `1e3` → `1000.0`.
- Brackets that only group: `(a * b) + c` → `a * b + c`.
- A trailing comma after the last item: `[1, 2,]` → `[1, 2]`, `{"a": 1,}` → `{"a": 1}`, and `g(a, b,)` → `g(a, b)`.
- A `;` at the end of a statement: `var n = 1;` → `var n = 1`.
- Symbol and word operators: `a && b` → `a and b`, `a || b` → `a or b`, and `!a` → `not a`.
- Region markers and line continuations: `#region` and `#endregion` lines, and a backslash at the end of a line, make no difference.
