# How Rosetta differs from the original Lua representer

Lua had no representer of its own, so the track used Basic, which splits the code into tokens line by line and renames nothing.
These are the Lua-specific changes:

- **Line breaks no longer matter.** Basic kept each line. For example, `local x = 1` and `local y = 2` on two lines used to get a different representation from the same code on one line, and now they generate the same representation. Lua's parser reads both as the same code.
- **A function declaration is the same as assigning a function.** For example, `function M.f(x) return x end` and `M.f = function(x) return x end` used to get different representations, and now generate the same representation. `function M:f(x)` and `M.f = function(self, x)` now generate the same representation too. Lua's manual defines the declaration as short for the assignment.
- **A call with one string or table argument is the same with or without brackets.** For example, `print "x"` and `print("x")` used to get different representations, and now generate the same representation. Lua reads both as the same call.
- **`,` and `;` between table fields are the same.** For example, `{1, 2; 3}` and `{1, 2, 3}` now generate the same representation. Lua accepts either one as a separator.
- **`require` makes no difference, and nor does the `local` that holds it**, as with other imports. For example, `local s = require("strings")` followed by `local x = 1` now generates the same representation as `local x = 1` on its own.
- **Functions and fields set on a table get placeholders.** If the solution defines the table, names such as `M.two_fer` and `self.count` get placeholders, and so do the names of fields in a table constructor. A name defined elsewhere, such as `string.format`, keeps its name. The names a student picks make no difference to how the solution works.
- **`local function f` and `local f = function` stay different**, because only the first can call itself.
- **Brackets around a call or `...` still count**, because they keep only its first value. For example, `local x = f()` and `local x = (f())` get different representations.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

Lua's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic gave each pair two representations.

- Quote style: `'you'` → `"you"`, `[[you]]` → `"you"`, and `[==[you]==]` → `"you"`.
- A line break straight after the opening brackets of a long string: `[[` followed by a new line and `you]]` → `[[you]]`.
- An escaped quote: `'a\'b'` → `"a'b"`.
- Number syntax: `0x1F` → `31`, `010` → `10`, `1.50` → `1.5` and `1e3` → `1000.0`. `1` and `1.0` stay apart, because Lua reads one as an integer and the other as a float.
- Brackets that only group: `(a * b) + c` → `a * b + c`.
- A call with one string or table argument written without brackets: `f "x"` → `f("x")`, `s:gmatch "."` → `s:gmatch('.')`, and `f {1}` → `f({1})`.
- The separator between table fields: `{1, 2; 3}` → `{1, 2, 3}`.
- A trailing separator after the last field: `{1, 2,}` → `{1, 2}`.
- A `;` at the end of a statement, and an empty statement: `x = 1;;` → `x = 1`.
- A function declaration and the assignment of a function: `function M.f(x) end` → `M.f = function(x) end`, and `function M:f(x) end` → `M.f = function(self, x) end`.
