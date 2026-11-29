# How Rosetta differs from the original Red representer

Red had no working representer of its own (the `exercism/red-representer` repository holds no code), so it used Basic, the token-based representation.
These are the Red-specific changes from Basic:

- **The names defined by the solution no longer matter.** These are the words set with `:`, a function's parameters and `/local` words, and the word that `foreach` or `repeat` gives each item. For example, `f: func [a /local b] [b: a]` and `g: func [x /local y] [y: x]` used to get different representations, and now generate the same representation. So do `foreach c "ab" [print c]` and `foreach d "ab" [print d]`.
- **Line breaks no longer matter.** For example, `x: 1` and `y: 2` on two lines now generate the same representation as `x: 1 y: 2` on one line.
- **A number is written as its value, and integers stay apart from floats.** For example, `1'000` and `1000` now generate the same representation, and so do `+1` and `1`. `1` and `1.0` still get different representations.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

Red's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic kept each of them as written.

- Number syntax: `1'000` → `1000`, `+1` → `1`, `1.50` → `1.5` and `1e3` → `1000.0`.
