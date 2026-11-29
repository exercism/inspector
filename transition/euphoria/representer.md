# How Rosetta differs from the original Euphoria representer

Euphoria had no representer of its own, so the track used Basic. Basic split the code at whitespace and kept every word, comments included. These are the Euphoria-specific changes from Basic:

- **Comments make no difference.** Basic had no way to find Euphoria's comments, so it kept them. For example, a function with a `-- note` line above it and the same function without it used to get different representations, and now generate the same representation.
- **Line breaks and spacing make no difference.** For example, `function f(integer n) return n * 2 end function` on one line and the same function over three lines now generate the same representation. Euphoria's parser reads both as the same function.
- **Rosetta renames every name the solution defines.** Basic renamed none. Rosetta renames routines, types, parameters, variables, constants, enum members, loop variables and the namespace a file declares. For example, `function double(integer n) return n * 2 end function` and `function twice(integer m) return m * 2 end function` now generate the same representation. The names a student picks make no difference to how the solution works.
- **`include` lines make no difference.** Rosetta drops them, with or without `public`, `export` or `global`, as imports. Basic kept them. For example, `public include std/math.e` followed by `constant A = 1`, and `constant A = 1` on its own, now generate the same representation. A solution that passes its tests has already loaded what it needs, so its `include` lines say nothing about its approach.
- **The `$` that may end a list of constants or enum members makes no difference.** For example, `constant A = 1, B = 2, $` and `constant A = 1, B = 2` now generate the same representation. Euphoria reads the `$` as an optional end marker.
- **Every Euphoria solution will get a new representation**, because Euphoria's version goes from Basic's 5 to 6.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

Euphoria's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic kept each of them as it was written.

- Quote style: `` `a\d` `` → `"a\\d"`, and `"""ab"""` → `"ab"`, for a raw string on one line. A character such as `'a'` stays apart from a string such as `"a"`.
- An escape in a string: `"a\"b"` → `` `a"b` ``.
- Number syntax: `#1F` → `31`, `0x1F` → `31`, `0b101` → `5`, `0t17` → `15`, `0d9` → `9`, `1_000` → `1000` and `.50` → `0.5`. `1` and `1.0` stay apart.
- Brackets that only group: `(a * b) + c` → `a * b + c`.
- A trailing comma in a sequence: `{1, 2,}` → `{1, 2}`.
- The `$` at the end of a list of constants or enum members: `constant A = 1, B = 2, $` → `constant A = 1, B = 2`.
- An include's path in quotes: `include "std/math.e"` → `include std/math.e`.
