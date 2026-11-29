Rosetta replaces Basic for Erlang. Erlang had no representer of its own, so the track used Basic.
[The README](../README.md#representer) lists the differences that apply to every language.

- Line breaks no longer make a difference.
- Rosetta renames every name the solution defines, and Basic renamed none.
- `-export` lists now make a difference. Basic dropped them.
- Strings, atoms and numbers are read as their values, so `'ok'` and `ok`, and `16#FF` and `255`, are the same.
- Spaces inside a string now make a difference.
- Every Erlang solution will get a new representation.

## Solutions that now share a representation

- Line breaks make no difference. Basic kept them.
  `f(X) -> X * 2.` on one line and the same function with its body on a line of its own were two representations. Now they're one.
- Rosetta renames the module, functions, variables, records and their fields, types and macros. A predefined macro such as `?MODULE` keeps its name, and so does `_`.
  `-record(p, {n}).` with `f(#p{n = N}) -> N.` and `-record(q, {m}).` with `f(#q{m = M}) -> M.` were two representations. Now they're one.
- `-behavior` and `-behaviour` share a representation.
  `-behavior(gen_server).` and `-behaviour(gen_server).` were two representations. Now they're one.

## Solutions that no longer share a representation

- Rosetta keeps `-export` and `-export_type`, because they aren't imports. Basic dropped them, as it dropped `-import`, `-include` and `-include_lib`.
  A module with `-export([f/1]).` and the same module with `-export([f/1, g/1]).` were one representation. Now they're two.
- Rosetta keeps the spaces inside a string.
  In the golden isogram solutions, `-define(EXCLUSIONS, " -").` and `-define(EXCLUSIONS, " - ").` were one representation. Now they're two.

## Other changes

- Every Erlang solution will get a new representation, because Erlang's version goes from Basic's 5 to 6.

## Spellings that share a representation

Erlang's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic kept each of them as it was written.

- Quote style: `'ok'` → `ok`.
- An escape and the character it stands for: `"a\sb"` → `"a b"`, and `"a\'b"` → `"a'b"`. Rosetta reads `\n`, `\t`, `\s`, `\\`, `\"` and `\'`, and any other escape keeps its spelling.
- Strings next to each other: `"a" "b"` → `"ab"`.
- Number spelling: `1_000` → `1000`, `16#FF` → `255`, `2#11` → `3`, `1.50` → `1.5` and `1.0e3` → `1000.0`. `1` and `1.0` stay apart, because Erlang reads `1.0` as a float.
- Brackets that only group: `(A * B) + C` → `A * B + C`.
- The spelling of `-behaviour`: `-behavior(gen_server).` → `-behaviour(gen_server).`.
