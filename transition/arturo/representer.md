Rosetta replaces Basic, the token-based representation that Arturo used before, because Arturo had no representer of its own.
[The README](../README.md#representer) lists the differences that apply to every language.

- The names chosen by the student make no difference.
- Line breaks and commas make no difference.
- A string in braces shares a representation with the same string in quotes.

## Solutions that now share a representation

- The names defined by the solution make no difference. These are labels such as `total: 0`, the names in `[a b]: ...`, the parameters of functions and methods, literal words such as `'x`, the names that an iterator such as `loop` or `map` gives its items, and the type after `define`.
  `total: year + 1` and `sum: year + 1`, each followed by the name, were two representations. Now they're one.
  `map xs [x] -> x * 2` and `map xs [item] -> item * 2` were two representations. Now they're one.
- Line breaks make no difference.
  `x: 1` and `y: 2` on two lines, and `x: 1 y: 2` on one line, were two representations. Now they're one.
- Commas make no difference, because Arturo's parser skips them.
  `x: [1, 2, 3]` and `x: [1 2 3]` were two representations. Now they're one.
- A string in braces on one line shares a representation with the same string in quotes.
  `x: {ab}` and `x: "ab"` were two representations. Now they're one.

## Spellings that share a representation

Arturo's parser reads each of these pairs as the same program, so Rosetta gives them one representation.

- Quote style: `{ab}` → `"ab"`, for a string in braces on one line.
- An escape in a string: `"a\tb"` → a string with a tab in it.
- Number spelling: `0x1F` → `31`, `0b101` → `5`, `0o17` → `15`, `1.50` → `1.5` and `1e3` → `1000.0`.
- Commas, which Arturo's parser skips: `[1, 2]` → `[1 2]`.
- Brackets around a single value: `(x) = 1` → `x = 1`.
