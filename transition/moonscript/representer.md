Rosetta replaces Basic for MoonScript, because MoonScript had no representer of its own.
[The README](../README.md#representer) lists the differences that apply to every language.

- Line breaks and indentation make no difference, so a body on its own line and on the same line share a representation.
- `f a, b` and `f(a, b)` share a representation, and so do `f!` and `f()`.
- A table with and without braces, and `{:count}` and `{count: count}`, share a representation.
- `import ... from` and the assignment of a `require` make no difference.

## Solutions that now share a representation

- Line breaks and indentation make no difference, so a body on the same line as its statement shares a representation with the body on its own line. Basic kept each line and the depth of its indentation.
  `f = (x) -> x + 1` and `f = (x) ->` with `x + 1` on the next line were two representations. Now they're one.
- A call with or without brackets shares a representation.
  `f a, b` and `f(a, b)` were two representations. Now they're one, and `f!` and `f()` are one too.
- A table without braces shares a representation with the same table in braces, and a shorthand key shares one with the key written out.
  `x = a: 1, b: 2` and `x = {a: 1, b: 2}` were two representations. Now they're one.
- `import ... from` and the assignment of a `require` make no difference, as other imports don't.
  `List = require "pl.List"` followed by `x = 1` and `x = 1` on its own were two representations. Now they're one.

## Other changes

- The fields assigned on `self`, a class or a table, such as `@count = 0` and `M.go = ->`, get placeholders, and so do table keys and class properties. A name defined elsewhere, such as `table.insert`, keeps its name.
- A class's constructor `new` and metamethods such as `__tostring` keep their names, because MoonScript and Lua call them by these names.
- The brackets around a call or `...` stay, because they keep only its first value.

## Spellings that share a representation

MoonScript's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic gave each pair two representations.

- Quote style: `'you'` → `"you"`, `[[you]]` → `"you"` and `[==[you]==]` → `"you"`. A single-quoted string never interpolates, so `'#{x}'` stays apart from `"#{x}"`.
- A line break straight after the opening brackets of a long string: `[[` followed by a new line and `you]]` → `[[you]]`.
- An escaped quote: `'a\'b'` → `"a'b"`.
- Number spelling: `0x1F` → `31`, `.5` → `0.5` and `1e3` → `1000.0`. `1` and `1.0` stay apart, because Lua reads one as an integer and the other as a float.
- Brackets that only group: `(a * b) + c` → `a * b + c`.
- A call with or without brackets: `f a, b` → `f(a, b)`, and `f!` → `f()`.
- A body on the same line as its statement: `if a then b` → `if a` with `b` on the next line, and the same for `->`, `else`, `when`, and loops with `do`.
- An empty parameter list: `() -> 1` → `-> 1`.
- A table without braces: `x = a: 1, b: 2` → `x = {a: 1, b: 2}`, `f x, a: 1` → `f x, {a: 1}`, and a table written as indented `key: value` lines after `=` → the same table in braces.
- The separators in a table: `{1, 2,}`, and `{1` and `2` on separate lines`}`, → `{1, 2}`.
- A shorthand key: `{:count}` → `{count: count}`.
