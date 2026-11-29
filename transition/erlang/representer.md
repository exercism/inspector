# How Rosetta differs from the original Erlang representer

Erlang had no representer of its own, so the track used Basic. These are the Erlang-specific changes from Basic:

- **Line breaks no longer make a difference.** For example, `f(X) -> X * 2.` on one line and the same function with its body on a line of its own used to get different representations, and now generate the same representation. Erlang's parser reads both as the same function.
- **Rosetta renames every name the solution defines.** Basic renamed none. Rosetta renames the module, functions, variables, records and their fields, types and macros. A predefined macro such as `?MODULE` keeps its name, and so does `_`. For example, `-record(p, {n}).` with `f(#p{n = N}) -> N.` and `-record(q, {m}).` with `f(#q{m = M}) -> M.` now generate the same representation. The names a student picks make no difference to how the solution works.
- **`-behavior` and `-behaviour` are the same.** For example, `-behavior(gen_server).` and `-behaviour(gen_server).` now generate the same representation. Erlang accepts both versions of the word for the same attribute.
- **`-export` lists now make a difference.** Rosetta keeps `-export` and `-export_type`, because they aren't imports. Basic dropped them, as it dropped `-import`, `-include` and `-include_lib`. For example, a module with `-export([f/1]).` and the same module with `-export([f/1, g/1]).` used to generate the same representation, and now get different ones. The export list decides which functions other modules can call, and a mentor might comment on a module that exports its helpers.
- **Spaces inside a string now make a difference.** For example, in the golden isogram solutions, `-define(EXCLUSIONS, " -").` and `-define(EXCLUSIONS, " - ").` used to generate the same representation, and now get different ones. The two strings are different values, so the code does something different.
- **Every Erlang solution will get a new representation**, because Erlang's version goes from Basic's 5 to 6.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

Erlang's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic kept each of them as it was written.

- Quote style: `'ok'` → `ok`.
- An escape and the character it stands for: `"a\sb"` → `"a b"`, and `"a\'b"` → `"a'b"`. Rosetta reads `\n`, `\t`, `\s`, `\\`, `\"` and `\'`, and any other escape stays as written.
- Strings next to each other: `"a" "b"` → `"ab"`.
- Number syntax: `1_000` → `1000`, `16#FF` → `255`, `2#11` → `3`, `1.50` → `1.5` and `1.0e3` → `1000.0`. `1` and `1.0` stay apart, because Erlang reads `1.0` as a float.
- Brackets that only group: `(A * B) + C` → `A * B + C`.
- The two versions of `-behaviour`: `-behavior(gen_server).` → `-behaviour(gen_server).`.
