# How Rosetta differs from the original Elm representer

These are the Elm-specific changes:

- **The module's list of what it exposes makes no difference.** Rosetta drops it, because every solution exposes what the tests use. The original representer printed it. For example, `module Main exposing (f, g)` and `module Main exposing (g, f)` used to get different representations, and now generate the same representation. So do `exposing (..)` and `exposing (f)`.
- **Brackets that only group make no difference.** The original representer printed every pair of brackets. Brackets around an operator expression inside another one stay, as in `(a + b) * c`, because the grammar writes `a + b * c` as one flat list. For example, `f x = g (h (x))` and `f x = g (h x)` now generate the same representation.
- **A hexadecimal number generates the same representation as its value.** The original representer kept it as it was written. For example, `f = 0x1F` and `f = 31` now generate the same representation.
- **A whole number and the same number written with `.0` are now different**, because Elm reads `100.0` as a Float. The original representer printed both as `100`. For example, in the golden bettys-bike-shop solutions, `toFloat pence / 100` and `toFloat pence / 100.0` used to generate the same representation, and now get different ones.
- **A constrained type variable such as `comparable2` keeps its name.** Elm reads every name that starts with `number`, `comparable`, `appendable` or `compappend` as a constraint, so Rosetta keeps all of them. The original representer kept only those four names exactly, and renamed `comparable2` like any other type variable. For example, `f : comparable2 -> comparable2 -> Bool` and `f : comparable3 -> comparable3 -> Bool` used to generate the same representation, and now get different ones. These names change which types a function accepts, so Rosetta treats them as Elm's own names and doesn't rename them.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

Elm's parser reads each of these pairs as the same program, so Rosetta gives them one representation.

- Quote style: `"""a"""` → `"a"`.
- An escape in a string and the character it stands for: `"a\u{41}"` → `"aA"`, and `"\'"` → `"'"`.
- Number syntax: `0x1F` → `31`, `1.50` → `1.5` and `1e3` → `1000.0`.
- Brackets that only group: `g (h (x))` → `g (h x)`, and `(g x)` → `g x`. Brackets around an operator expression inside another one stay, as in `(a * b) + c`.
