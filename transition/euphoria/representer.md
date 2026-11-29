Rosetta replaces Basic for Euphoria. Euphoria had no representer of its own, so the track used Basic, which split the code at whitespace and kept every word, comments included.
[The README](../README.md#representer) lists the differences that apply to every language.

- Comments make no difference. Basic kept them.
- Line breaks and spacing make no difference.
- Rosetta renames every name the solution defines, and Basic renamed none.
- `include` lines make no difference.
- Strings and numbers are read as their values, so `#1F`, `0x1F` and `31` are the same.
- Every Euphoria solution will get a new representation.

## Solutions that now share a representation

- Rosetta drops every comment. Basic had no way to find Euphoria's comments, so it kept them.
  A function with a `-- note` line above it and the same function without it were two representations. Now they're one.
- Line breaks make no difference. Basic kept them.
  `function f(integer n) return n * 2 end function` on one line and the same function over three lines were two representations. Now they're one.
- Rosetta renames routines, types, parameters, variables, constants, enum members, loop variables and the namespace a file declares.
  `function double(integer n) return n * 2 end function` and `function twice(integer m) return m * 2 end function` were two representations. Now they're one.
- Rosetta drops `include` lines, with or without `public`, `export` or `global`, as imports. Basic kept them.
  `public include std/math.e` followed by `constant A = 1`, and `constant A = 1` on its own, were two representations. Now they're one.
- The `$` that may end a list of constants or enum members makes no difference.
  `constant A = 1, B = 2, $` and `constant A = 1, B = 2` were two representations. Now they're one.

## Other changes

- Every Euphoria solution will get a new representation, because Euphoria's version goes from Basic's 5 to 6.

## Spellings that share a representation

Euphoria's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic kept each of them as it was written.

- Quote style: `` `a\d` `` → `"a\\d"`, and `"""ab"""` → `"ab"`, for a raw string on one line. A character such as `'a'` stays apart from a string such as `"a"`.
- An escape in a string: `"a\"b"` → `` `a"b` ``.
- Number spelling: `#1F` → `31`, `0x1F` → `31`, `0b101` → `5`, `0t17` → `15`, `0d9` → `9`, `1_000` → `1000` and `.50` → `0.5`. `1` and `1.0` stay apart.
- Brackets that only group: `(a * b) + c` → `a * b + c`.
- A trailing comma in a sequence: `{1, 2,}` → `{1, 2}`.
- The `$` at the end of a list of constants or enum members: `constant A = 1, B = 2, $` → `constant A = 1, B = 2`.
- An include's path in quotes: `include "std/math.e"` → `include std/math.e`.
