# How Rosetta differs from the original Futhark representer

Futhark had no representer of its own, so the track used Basic, which splits the code into words, keeps line breaks and renames nothing.
[suggestions.md](./suggestions.md) lists further changes for the maintainers to discuss.

These are the Futhark-specific changes from Basic:

- **A top-level `let` and `def` are the same**, because Futhark's parser reads them the same way. `entry` and `local` stay as they are. For example, `let is_leap (y: i32): bool = ...` and `def is_leap (y: i32): bool = ...` used to get different representations, and now generate the same representation.
- **The `in` between two `let`s no longer matters.** For example, `let a = 1 in let b = 2 in b` and `let a = 1 let b = 2 in b` now generate the same representation. Futhark's parser reads both as the same code.
- **A comma after the last item no longer matters.** For example, `[1, 2,]` and `[1, 2]` now generate the same representation, and so do `{a = 1,}` and `{a = 1}`. Futhark's parser ignores the comma.
- **A number keeps its type suffix.** We write each number as its value, so `0x80u32` and `128u32` now generate the same representation, but `1i32`, `1i64` and `1` stay apart. Numbers of different types can behave differently, so Basic kept them apart too.
- **Only `\n` escapes are read.** Any other escape keeps its spelling, and a character such as `'a'` stays apart from the string `"a"`. Basic kept every escape as written, and a character and a string are different types.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

Futhark's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic kept each of them as written.

- A top-level `let` and `def`: `let f x = x` → `def f x = x`.
- Number syntax: `1_000` → `1000`, `0x1F` → `31`, `0b101` → `5`, `1.50` → `1.5`, `1e3` → `1000.0`, `0x80u32` → `128u32`, `1.50f32` → `1.5f32` and `1f64` → `1.0f64`.
- Brackets that only group: `(a * b) + c` → `a * b + c`, `(g a) b` → `g a b`, `def f (x) = x` → `def f x = x` and `([]i32)` → `[]i32`.
- An `in` between two `let`s: `let a = 1 in let b = 2 in b` → `let a = 1 let b = 2 in b`.
- A comma after the last item: `[1, 2,]` → `[1, 2]`, and `{a = 1,}` → `{a = 1}`.
- An escape and the character it stands for: `"a\nb"` → the string with a real line break.
