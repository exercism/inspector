# How Rosetta differs from the original MoonScript representer

MoonScript had no representer of its own, so the track used Basic, which splits the code into tokens line by line and renames nothing.
These are the MoonScript-specific changes:

- **Line breaks and indentation no longer matter**, so a body on the same line as its statement is the same as a body on its own line. Basic kept each line and the depth of its indentation. For example, `f = (x) -> x + 1` used to get a different representation from `f = (x) ->` with `x + 1` on the next line, and now they generate the same representation.
- **A call is the same with or without brackets.** For example, `f a, b` and `f(a, b)` used to get different representations, and now generate the same representation, and so do `f!` and `f()`. MoonScript's parser reads them as the same call.
- **A table is the same with or without braces, and a shorthand key is the same as the key written out.** For example, `x = a: 1, b: 2` and `x = {a: 1, b: 2}` now generate the same representation, and so do `{:count}` and `{count: count}`. MoonScript's parser reads them as the same table.
- **`import ... from` and assigning a `require` make no difference**, as with other imports. For example, `List = require "pl.List"` followed by `x = 1` now generates the same representation as `x = 1` on its own.
- **Fields, table keys and class properties get placeholders.** This covers the fields assigned on `self`, a class or a table, such as `@count = 0` and `M.go = ->`. A name defined elsewhere, such as `table.insert`, keeps its name.
- **A class's `new` and metamethods such as `__tostring` keep their names**, because MoonScript and Lua call them by these names.
- **Brackets around a call or `...` still count**, because they keep only its first value.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

MoonScript's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic gave each pair two representations.

- Quote style: `'you'` → `"you"`, `[[you]]` → `"you"` and `[==[you]==]` → `"you"`. A single-quoted string never interpolates, so `'#{x}'` stays apart from `"#{x}"`.
- A line break straight after the opening brackets of a long string: `[[` followed by a new line and `you]]` → `[[you]]`.
- An escaped quote: `'a\'b'` → `"a'b"`.
- Number syntax: `0x1F` → `31`, `.5` → `0.5` and `1e3` → `1000.0`. `1` and `1.0` stay apart, because Lua reads one as an integer and the other as a float.
- Brackets that only group: `(a * b) + c` → `a * b + c`.
- A call with or without brackets: `f a, b` → `f(a, b)`, and `f!` → `f()`.
- A body on the same line as its statement: `if a then b` → `if a` with `b` on the next line, and the same for `->`, `else`, `when`, and loops with `do`.
- An empty parameter list: `() -> 1` → `-> 1`.
- A table without braces: `x = a: 1, b: 2` → `x = {a: 1, b: 2}`, `f x, a: 1` → `f x, {a: 1}`, and a table written as indented `key: value` lines after `=` → the same table in braces.
- The separators in a table: `{1, 2,}`, and `{1` and `2` on separate lines`}`, → `{1, 2}`.
- A shorthand key: `{:count}` → `{count: count}`.
