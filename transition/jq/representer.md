Rosetta replaces Basic for jq, because jq had no representer of its own.
[The README](../README.md#representer) lists the differences that apply to every language.

- Line breaks and indentation make no difference.
- `.a`, `."a"` and `.["a"]` share a representation, and so do `{a}`, `{"a": .a}` and `{a: .a}`.
- `x?` and `try x` share a representation.
- `elif` and an `if` inside `else`, and an `if` with and without `else .`, share a representation.
- In a solution that tree-sitter-jq can't parse, `last | add` and `last|add` no longer share a representation.

## Solutions that now share a representation

- Line breaks and indentation make no difference. Basic kept each line and the width of its indentation.
  `.x` with `| .y` on the next line and `.x | .y` were two representations. Now they're one.
- A field and an index with the same string share a representation.
  `.["optional ingredients"]` and `."optional ingredients"` were two representations. Now they're one.
- An object key with and without quotes, and a key given on its own, share a representation.
  `{a}` and `{a: .a}` were two representations. Now they're one, and so are `. as {$a} | $a` and `. as {a: $a} | $a`.
- `?` and `try` share a representation.
  `.a?` and `try .a` were two representations. Now they're one.
- `elif` shares a representation with an `if` inside the `else`, and an `if` without an `else` shares one with the same `if` with `else .`.
  `if . then 1 end` and `if . then 1 else . end` were two representations. Now they're one.

## Solutions that no longer share a representation

- tree-sitter-jq can't parse a pipe in an object's value without brackets, such as `{total: last | add}`, so a solution with one gets Basic's representation. jq has no Rouge lexer, so Basic splits such a solution only at spaces.
  Two bird-count solutions with `{total: last | add}` and `{total: last|add}` were one representation. Now they're two.

## Other changes

- A variable keeps its `$`, so a variable and a function with the same name stay apart.
  In `def x: 1; . as $x | $x`, `$x` and `x` get different placeholders.

## Spellings that share a representation

jq's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic gave each pair two representations.

- A field and an index with a string: `.a` → `.["a"]`, `."a b"` → `.["a b"]`, and `.a.b` → `.a["b"]`.
- Quotes around an object key: `{a: 1}` → `{"a": 1}`.
- A key given on its own: `{a}` → `{a: .a}`, `{"a"}` → `{a: .a}`, and `{$a}` → `{a: $a}`, also in a pattern, so `. as {$a}` → `. as {a: $a}`.
- `?` and `try`: `.a?` → `try .a`.
- `elif` and an `if` inside the `else`: `if . then 1 elif . then 2 else 3 end` → `if . then 1 else if . then 2 else 3 end end`.
- An `if` without an `else`: `if . then 1 end` → `if . then 1 else . end`.
- An escape and the character it stands for: `"a\nb"` → the string with a real line break. Rosetta reads `\n`, `\"` and `\\`, and any other escape keeps its spelling.
- Number spelling: `.8` → `0.8`, `1.50` → `1.5` and `1e3` → `1000.0`. `1` and `1.0` stay apart.
- Brackets that only group: `{a: (.b)}` → `{a: .b}`, and `. * (2)` → `. * 2`.
