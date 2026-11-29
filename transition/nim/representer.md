# How Rosetta differs from the original Nim representer

These are the Nim-specific changes:

- **Names are renamed inside every statement.** The original representer only rewrote `let`, `var` and `const` sections, routines and calls, and copied every other statement as it was written, such as `if`, `for`, `while`, `case`, `return` and assignments. So a parameter used inside them kept its name. For example, `proc f(n: int): int =` with `return n + 1`, and the same with `m` for `n`, used to get different representations, and now generate the same representation.
- **Grouping brackets inside those statements no longer matter either.** For example, `if (n > 1):` and `if n > 1:` used to get different representations, and now generate the same representation.
- **Types, fields and enum values are renamed.** The original representer left type sections as written. We also rename the variables of `for`, the names in a tuple such as `let (a, b) = pair`, and generic parameters such as the `T` in `proc f[T]`. For example, `type Color* = enum` and `type Colour* = enum`, with the same values, now generate the same representation.
- **`toUpper` and `to_upper` are the same.** Both representers treat `helloWorld`, `hello_world` and `helloworld` as one name, as Nim does, but the original representer kept each name it didn't rename exactly as the student typed it. We write every name with its first letter as written and the rest in lower case without underscores. For example, `let a = toUpper(s)` and `let a = to_upper(s)` used to get different representations, and now generate the same representation. The mapping gives each name in that form too.
- **Every parameter in a group is read.** The original representer only read the first name of a group of parameters that share a type, so `proc f(a, b: int)` lost its `b`. We write it as `proc f(a: int; b: int)`, so `proc f(a, b: int)` and `proc f(a: int, b: int)` now generate the same representation.
- **Escapes stay as written.** The original representer printed each string as its value, so `"\x41"` and `"A"` used to generate the same representation. Now they're different. Rosetta keeps each escape as written for now, and [suggestions.md](./suggestions.md) proposes reading them again.
- **`include` and `export` make no difference**, and nor do `import` and `from`. The original representer kept each `import` and `from` statement, with the modules sorted, so `import strutils, math` followed by `let x = 1` used to differ from `let x = 1` on its own. Now they generate the same representation.
- **`a-1` without spaces is read as a call.** The grammar reads `s.len-1` as `s.len(-1)`, so it no longer generates the same representation as `s.len - 1`, as it did in the original representer. Two reverse-string solutions in the golden data split because of this. This is a mistake in the grammar, and [suggestions.md](./suggestions.md) proposes reading it as a subtraction.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

Nim's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
The original representer did the same, apart from hexadecimal, octal and binary numbers (`0x1F` and `31` used to be different), an operator and a call to it, parameters that share a type, the case and underscores of names, and brackets inside the statements it copied as written.

- Number syntax: `1_000` → `1000`, `0x1F` → `31`, `0b101` → `5`, `0o17` → `15`, `1.50` → `1.5`, `1e3` → `1000.0` and `1_000'i64` → `1000'i64`.
- The case and underscores of a name after its first letter: `toUpperAscii` → `toupperascii`, and `foo_bar` → `fooBar`.
- Brackets that only group: `(a * b) + c` → `a * b + c`.
- A command and a call: `echo 1, 2` → `echo(1, 2)`.
- An operator and a call to it: `` `+`(a, b) `` → `a + b`.
- Empty brackets after a routine's name: `proc f = discard` → `proc f() = discard`.
- Parameters that share a type: `proc f(a, b: int)` → `proc f(a: int; b: int)`, and `proc f(a: int, b: int)` → `proc f(a: int; b: int)`.
- The two ways to write a format string: `&"x {a}"` → `fmt"x {a}"`.
- A trailing comma after the last item: `@[1, 2,]` → `@[1, 2]`.
- A `;` at the end of a statement: `let n = 1;` → `let n = 1`.

