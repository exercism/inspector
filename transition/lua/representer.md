Rosetta replaces Basic for Lua, because Lua had no representer of its own.
[The README](../README.md#representer) lists the differences that apply to every language.

- Line breaks make no difference.
- `function M.f(x)` and `M.f = function(x)` share a representation, and so do `function M:f(x)` and `M.f = function(self, x)`.
- `f "x"` and `f("x")` share a representation.
- `,` and `;` between table fields share a representation.
- `require` calls, and the `local` that holds one, make no difference.

## Solutions that now share a representation

- Line breaks make no difference. Basic kept each line.
  `local x = 1` and `local y = 2` on two lines, and the same code on one line, were two representations. Now they're one.
- A function declaration shares a representation with the assignment of a function.
  `function M.f(x) return x end` and `M.f = function(x) return x end` were two representations. Now they're one.
- A call with one string or table argument written without brackets shares a representation with the call with brackets.
  `print "x"` and `print("x")` were two representations. Now they're one.
- The separators between table fields share a representation.
  `{1, 2; 3}` and `{1, 2, 3}` were two representations. Now they're one.
- A `require` call makes no difference, as other imports don't, and nor does the `local` that holds it.
  `local s = require("strings")` followed by `local x = 1` and `local x = 1` on its own were two representations. Now they're one.

## Other changes

- The functions and fields set on a table defined by the solution, such as `M.two_fer` and `self.count`, get placeholders, and so do the names of fields in a table constructor. A name defined elsewhere, such as `string.format`, keeps its name.
- `local function f` stays apart from `local f = function`, because only the first can call itself.
- The brackets around a call or `...` stay, because they keep only its first value.
  `local x = f()` and `local x = (f())` get two representations.

## Spellings that share a representation

Lua's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic gave each pair two representations.

- Quote style: `'you'` → `"you"`, `[[you]]` → `"you"`, and `[==[you]==]` → `"you"`.
- A line break straight after the opening brackets of a long string: `[[` followed by a new line and `you]]` → `[[you]]`.
- An escaped quote: `'a\'b'` → `"a'b"`.
- Number spelling: `0x1F` → `31`, `010` → `10`, `1.50` → `1.5` and `1e3` → `1000.0`. `1` and `1.0` stay apart, because Lua reads one as an integer and the other as a float.
- Brackets that only group: `(a * b) + c` → `a * b + c`.
- A call with one string or table argument written without brackets: `f "x"` → `f("x")`, `s:gmatch "."` → `s:gmatch('.')`, and `f {1}` → `f({1})`.
- The separator between table fields: `{1, 2; 3}` → `{1, 2, 3}`.
- A trailing separator after the last field: `{1, 2,}` → `{1, 2}`.
- A `;` at the end of a statement, and an empty statement: `x = 1;;` → `x = 1`.
- A function declaration and the assignment of a function: `function M.f(x) end` → `M.f = function(x) end`, and `function M:f(x) end` → `M.f = function(self, x) end`.
