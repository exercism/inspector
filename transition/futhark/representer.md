Rosetta replaces Basic for Futhark, because Futhark had no representer of its own. Basic splits the code into words, keeps line breaks and renames nothing.
[The README](../README.md#representer) lists the differences that apply to every language.
[suggestions.md](./suggestions.md) lists further changes for the maintainers to discuss.

- A top-level `let` and `def` make no difference.
- The `in` between two `let`s makes no difference.
- A comma after the last item makes no difference.
- A number keeps its type suffix, so `0x80u32` and `128u32` share a representation, and `1i32` and `1` stay apart.

## Solutions that now share a representation

- Futhark's parser reads a top-level `let` as `def`, so the two share a representation. `entry` and `local` stay as they are.
  `let is_leap (y: i32): bool = ...` and `def is_leap (y: i32): bool = ...` were two representations. Now they're one.
- The `in` between two `let`s makes no difference.
  `let a = 1 in let b = 2 in b` and `let a = 1 let b = 2 in b` were two representations. Now they're one.
- A comma after the last item makes no difference.
  `[1, 2,]` and `[1, 2]` were two representations, and so were `{a = 1,}` and `{a = 1}`. Now each pair is one.
- A number with a type suffix shares a representation with the same value and suffix written another way. The suffix stays, so `1i32`, `1i64` and `1` stay apart.
  `0x80u32` and `128u32` were two representations. Now they're one.

## Spellings that share a representation

Futhark's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic kept each of them as written.

- A top-level `let` and `def`: `let f x = x` → `def f x = x`.
- Number spelling: `1_000` → `1000`, `0x1F` → `31`, `0b101` → `5`, `1.50` → `1.5`, `1e3` → `1000.0`, `0x80u32` → `128u32`, `1.50f32` → `1.5f32` and `1f64` → `1.0f64`.
- Brackets that only group: `(a * b) + c` → `a * b + c`, `(g a) b` → `g a b`, `def f (x) = x` → `def f x = x` and `([]i32)` → `[]i32`.
- An `in` between two `let`s: `let a = 1 in let b = 2 in b` → `let a = 1 let b = 2 in b`.
- A comma after the last item: `[1, 2,]` → `[1, 2]`, and `{a = 1,}` → `{a = 1}`.
- An escape and the character it stands for: `"a\nb"` → the string with a real line break. Any other escape keeps its spelling, and a character such as `'a'` stays apart from the string `"a"`.
