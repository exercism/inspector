Rosetta replaces Basic, the token-based representation that Cairo used before, because Cairo had no representer of its own.
[The README](../README.md#representer) lists the differences that apply to every language.

- The names chosen by the student make no difference, including the names of structs, their fields and enum variants.
- Line breaks and indentation make no difference.
- Trailing commas, empty statements and shorthand fields share a representation with their longer spellings.
- `const fn` and `fn` share a representation.

## Solutions that now share a representation

- The names defined by the solution make no difference. These are its modules, types and their type parameters, traits, impls, functions, constants, fields, enum variants, local variables, parameters, and the variables bound by loops, `if let` and patterns.
  `pub fn add(x: u32)` with `let total = x + 1; total`, and `pub fn plus(y: u32)` with `let sum = y + 1; sum`, were two representations. Now they're one.
  `struct Point { x: u32 }` and `struct Pt { y: u32 }` were two representations. Now they're one.
- Line breaks and indentation make no difference.
  `fn f() -> u32 { 1 }` on one line and the same function on three lines were two representations. Now they're one.
- The brackets around the condition of an `if` make no difference.
  `if (a > 1) { true } else { false }` and `if a > 1 { true } else { false }` were two representations. Now they're one.
- A trailing comma after the last item and an empty statement make no difference.
  `fn f(a: u32, b: u32,)` and `fn f(a: u32, b: u32)` were two representations. Now they're one.
- A shorthand field shares a representation with the field written in full.
  `P { x }` and `P { x: x }` were two representations. Now they're one.
- `const` before `fn` makes no difference.
  `pub const fn expected_minutes_in_oven() -> u32` and `pub fn expected_minutes_in_oven() -> u32`, with the same body, were two representations. Now they're one.

## Spellings that share a representation

Cairo's parser reads each of these pairs as the same program, so Rosetta gives them one representation.

- Number spelling: `1_000` → `1000`, `0x1F` → `31`, `0o17` → `15` and `0b101` → `5`, with or without a type suffix, as in `0x1F_u8` → `31_u8`.
- Brackets that only group: `(a * b) + 1` → `a * b + 1`, and `if (a > 1)` → `if a > 1`.
- A trailing comma after the last item: `fn f(a: u32, b: u32,)` → `fn f(a: u32, b: u32)`, and `g(1, 2,)` → `g(1, 2)`.
- An empty statement: `let a = 1;;` → `let a = 1;`.
- A shorthand field and the field written in full: `P { x }` → `P { x: x }`, and `let P { x } = p;` → `let P { x: x } = p;`.
