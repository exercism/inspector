# How Rosetta differs from the original OCaml representer

OCaml had no representer of its own, so the track used Basic, which splits the code into tokens line by line and renames nothing.
These are the OCaml-specific changes:

- **Line breaks no longer matter.** Basic kept each line. For example, `let f x =` with `x + 1` on the next line used to get a different representation from `let f x = x + 1`, and now they generate the same representation.
- **`;;`, a `|` before the first case and a `;` after the last item make no difference.** For example, `let a = 1;;` and `let a = 1` used to get different representations, and now generate the same representation, and so do `match x with | 0 -> 1 | _ -> 2` and `match x with 0 -> 1 | _ -> 2`.
- **`begin ... end` is the same as brackets.** For example, `let f x = begin x * 2 end` and `let f x = (x * 2)` now generate the same representation.
- **A punned label or record field is the same as the one written out.** For example, `let f ~n = n` and `let f ~n:n = n` used to get different representations, and now generate the same representation, and so do `{ name }` and `{ name = name }`.
- **A local open still counts, and `let open M in e` is the same as `M.(e)`.** The `open` lines at the top of a module make no difference, as before. For example, `let open List in map g xs` and `List.(map g xs)` now generate the same representation. OCaml's parser reads both as opening `List` for that one expression.
- **We ignore `.mli` interface files.** Basic read them, so a solution with an extra `leap.mli` used to get a different representation from the same `leap.ml` on its own. Now they generate the same representation. An interface file only lists what the `.ml` file defines, so it says nothing about the approach.
- **Every name the solution defines is renamed**, including operators, labels, types, constructors, exceptions, record fields, type variables, modules, module types, classes, methods and instance variables.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

OCaml's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic gave each pair two representations.

- Quote style: `{|you|}` → `"you"`, and `{x|you|x}` → `"you"`.
- An escape and the character it stands for: `{|say "hi"|}` → `"say \"hi\""`. Rosetta reads `\n`, `\t`, `\r`, `\b`, `\\`, `\"`, `\'` and `\ `, and any other escape keeps its spelling. A character keeps its text, so `'a'` and `"a"` stay apart.
- A backslash at the end of a line inside a string: `"a\` followed by a new line and `b"` → `"ab"`.
- Number syntax: `1_000` → `1000`, `0x1F` → `31`, `0o17` → `15`, `0b101` → `5`, `1.` → `1.0`, `1.50` → `1.5` and `1e3` → `1000.`. An integer stays apart from a float, and a number with a type suffix, such as `10L`, keeps its text.
- Brackets that only group: `(a * b) + c` → `a * b + c`, `g (x)` → `g x`, and `begin a * b end` → `(a * b)`.
- A `|` before the first case: `match x with | 0 -> 1 | _ -> 2` → `match x with 0 -> 1 | _ -> 2`, `type t = | A | B` → `type t = A | B`, and `` [ | `A | `B ] `` → `` [ `A | `B ] ``.
- A `;` after the last item: `[1; 2;]` → `[1; 2]`.
- A `;;` between top-level definitions: `let a = 1;;` → `let a = 1`.
- A punned label or record field: `~n` → `~n:n`, and `{ w }` → `{ w = w }`.
- A local open: `let open List in map g xs` → `List.(map g xs)`.

