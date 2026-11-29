# How Rosetta differs from the original Odin representer

Odin had no representer of its own, so the track used Basic. Rouge has no Odin lexer, so Basic split the code at whitespace, dropped the `import` lines and renamed nothing.
These are the Odin-specific changes:

- **Comments and layout no longer matter.** Basic kept comments, line breaks, semicolons, trailing commas and the placing of braces. For example, `x :: 1` with a `// hi` comment above it used to get a different representation from `x :: 1` on its own, and now they generate the same representation. The same goes for a procedure with its body on one line and on three lines.
- **A `do` is the same as braces.** For example, `if x > 1 do return 1` and `if x > 1 { return 1 }` used to get different representations, and now generate the same representation. Odin's parser reads both as the same block.
- **The two ternaries are the same.** For example, `return 1 if b > 0 else 2` and `return b > 0 ? 1 : 2` now generate the same representation. Both pick the same value in the same way.
- **A single result in brackets is the same as one without.** For example, `proc() -> (int)` and `proc() -> int` now generate the same representation. The brackets of a type assertion such as `v.(int)` still count.
- **Raw strings and escapes are read as their text.** For example, `` x :: `a` `` and `x :: "\x61"` used to get different representations, and now generate the same representation. An escape for a byte above 127, such as `"\xff"`, keeps its spelling.
- **Every name the solution defines is renamed**, including its package, procedures, structs, unions, enums and their values, constants, struct fields, labels, named results and polymorphic names such as `$T`. `_` keeps its name, and so does the alias of an import, such as `str` in `import str "core:strings"`.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

Odin's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic gave each pair two representations.

- Quote style: `` `you` `` → `"you"`.
- An escape and the character it stands for: `"\x41"` → `"A"`, `"\u0041"` → `"A"` and `"\101"` → `"A"`.
- Number syntax: `1_000` → `1000`, `0x1F` → `31`, `0b101` → `5`, `0o17` → `15`, `1.50` → `1.5` and `1e3` → `1000.0`.
- Brackets that only group: `(a * b) + c` → `a * b + c`, and `-> (int)` → `-> int` for a single result.
- A `;` at the end of a statement: `x := 1;` → `x := 1`.
- A trailing comma after the last item: `[]int{1, 2,}` → `[]int{1, 2}`.
- A `do` and braces: `if a > b do return a` → `if a > b { return a }`.
- The two ways to write a ternary: `a if b > 0 else c` → `b > 0 ? a : c`.

