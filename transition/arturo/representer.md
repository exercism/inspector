# How Rosetta differs from the original Arturo representer

Arturo had no representer of its own, so it used Basic, the token-based representation.
These are the Arturo-specific changes from Basic:

- **The names defined by the solution no longer matter.** These are labels such as `total: 0`, the names in `[a b]: ...`, the parameters of functions and methods, literal words such as `'x`, the names given to items by an iterator such as `loop` or `map`, and the type after `define`. For example, `total: year + 1` and `sum: year + 1`, each followed by the name, used to get different representations, and now generate the same representation. So do `map xs [x] -> x * 2` and `map xs [item] -> item * 2`.
- **Line breaks no longer matter.** For example, `x: 1` and `y: 2` on two lines, and `x: 1 y: 2` on one line, now generate the same representation.
- **Commas no longer matter**, because Arturo's parser skips them. For example, `x: [1, 2, 3]` and `x: [1 2 3]` now generate the same representation.
- **A string in braces on one line and the same string in quotes are the same.** For example, `x: {ab}` and `x: "ab"` now generate the same representation. Arturo reads both as the same string.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

Arturo's parser reads each of these pairs as the same program, so Rosetta gives them one representation.

- Quote style: `{ab}` → `"ab"`, for a string in braces on one line.
- An escape in a string: `"a\tb"` → a string with a tab in it.
- Number syntax: `0x1F` → `31`, `0b101` → `5`, `0o17` → `15`, `1.50` → `1.5` and `1e3` → `1000.0`.
- Commas, which Arturo's parser skips: `[1, 2]` → `[1 2]`.
- Brackets around a single value: `(x) = 1` → `x = 1`.
