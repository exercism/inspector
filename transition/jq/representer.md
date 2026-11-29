# How Rosetta differs from the original jq representer

jq had no representer of its own, so the track used Basic. These are the jq-specific changes from Basic:

- **Line breaks and indentation make no difference.** Basic kept each line and the width of its indentation. For example, `.x` with `| .y` on the next line and `.x | .y` used to get different representations, and now generate the same representation. jq's parser reads both as the same filter.
- **A field and an index with the same string are the same.** For example, `.["optional ingredients"]` and `."optional ingredients"` now generate the same representation, and so do `.a` and `.["a"]`. jq reads `.a` as short for `.["a"]`.
- **An object key with and without quotes, and a key given on its own, are the same.** For example, `{a}`, `{"a": .a}` and `{a: .a}` now generate the same representation, and so do `. as {$a} | $a` and `. as {a: $a} | $a`. jq reads each of these as the same object.
- **`x?` and `try x` are the same.** For example, `.a?` and `try .a` now generate the same representation. jq reads `x?` as short for `try x`.
- **`elif` is the same as an `if` inside the `else`, and an `if` without an `else` is the same as the `if` with `else .`.** For example, `if . then 1 end` and `if . then 1 else . end` now generate the same representation. jq's parser reads each pair as the same code.
- **A variable keeps its `$`**, so a variable and a function with the same name stay apart. For example, in `def x: 1; . as $x | $x`, `$x` and `x` get different placeholders.
- **In a solution that tree-sitter-jq can't parse, `last | add` and `last|add` no longer generate the same representation.** tree-sitter-jq can't parse a pipe in an object's value without brackets, such as `{total: last | add}`, so a solution with one gets Basic's representation. jq has no Rouge lexer, so Basic splits such a solution only at spaces. For example, two bird-count solutions with `{total: last | add}` and `{total: last|add}` used to generate the same representation, and now get different ones. This only affects the solutions that tree-sitter-jq can't parse (21 of the 400 golden solutions), and [suggestions.md](./suggestions.md) proposes trying a newer grammar for them.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

jq's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic gave each pair two representations.

- A field and an index with a string: `.a` → `.["a"]`, `."a b"` → `.["a b"]`, and `.a.b` → `.a["b"]`.
- Quotes around an object key: `{a: 1}` → `{"a": 1}`.
- A key given on its own: `{a}` → `{a: .a}`, `{"a"}` → `{a: .a}`, and `{$a}` → `{a: $a}`, also in a pattern, so `. as {$a}` → `. as {a: $a}`.
- `?` and `try`: `.a?` → `try .a`.
- `elif` and an `if` inside the `else`: `if . then 1 elif . then 2 else 3 end` → `if . then 1 else if . then 2 else 3 end end`.
- An `if` without an `else`: `if . then 1 end` → `if . then 1 else . end`.
- An escape and the character it stands for: `"a\nb"` → the string with a real line break. Rosetta reads `\n`, `\"` and `\\`, and any other escape keeps its spelling.
- Number syntax: `.8` → `0.8`, `1.50` → `1.5` and `1e3` → `1000.0`. `1` and `1.0` stay apart.
- Brackets that only group: `{a: (.b)}` → `{a: .b}`, and `. * (2)` → `. * 2`.
