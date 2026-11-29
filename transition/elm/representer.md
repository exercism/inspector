Rosetta replaces `exercism/elm-representer` for Elm.
[The README](../README.md#representer) lists the differences that apply to every language.

- The module's list of what it exposes makes no difference.
- Brackets that only group make no difference.
- Hexadecimal numbers are read as their values, so `0x1F` and `31` are the same.
- `100` and `100.0` are now different.
- A type variable such as `comparable2` keeps its name.

## Solutions that now share a representation

- Rosetta drops the module's list of what it exposes, because every solution exposes what the tests use. The old representer printed it.
  `module Main exposing (f, g)` and `module Main exposing (g, f)` were two representations. Now they're one, and so are `exposing (..)` and `exposing (f)`.
- Brackets that only group make no difference. The old representer printed every pair of brackets. Brackets around an operator expression inside another one stay, as in `(a + b) * c`, because the grammar writes `a + b * c` as one flat list.
  `f x = g (h (x))` and `f x = g (h x)` were two representations. Now they're one.
- A hexadecimal number shares a representation with its value. The old representer kept it as it was written.
  `f = 0x1F` and `f = 31` were two representations. Now they're one.

## Solutions that no longer share a representation

- A whole number and the same number written with `.0` are now different, because Elm reads `100.0` as a Float. The old representer printed both as `100`.
  In the golden bettys-bike-shop solutions, `toFloat pence / 100` and `toFloat pence / 100.0` were one representation. Now they're two.
- A constrained type variable keeps its name if it starts with `number`, `comparable`, `appendable` or `compappend`, because Elm reads every such name as a constraint. The old representer kept only those four names exactly, and renamed `comparable2` like any other type variable.
  `f : comparable2 -> comparable2 -> Bool` and `f : comparable3 -> comparable3 -> Bool` were one representation. Now they're two.

## Spellings that share a representation

Elm's parser reads each of these pairs as the same program, so Rosetta gives them one representation.

- Quote style: `"""a"""` → `"a"`.
- An escape in a string and the character it stands for: `"a\u{41}"` → `"aA"`, and `"\'"` → `"'"`.
- Number spelling: `0x1F` → `31`, `1.50` → `1.5` and `1e3` → `1000.0`.
- Brackets that only group: `g (h (x))` → `g (h x)`, and `(g x)` → `g x`. Brackets around an operator expression inside another one stay, as in `(a * b) + c`.
