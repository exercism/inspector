# How Rosetta differs from the original Zig representer

The original representer joined the solution files and removed blank lines and trailing spaces. It never changed a name, and it kept the code as it was written.

These are the Zig-specific changes:

- **The names defined by the solution no longer matter.** Rosetta renames functions, constants, variables, parameters, the variables of payloads such as `|item|`, labels, struct fields, enum values and error names. `_` keeps its name, because it discards a value. The original representer kept every name. For example, `fn total(a: u32) u32 { return a; }` and `fn sum(b: u32) u32 { return b; }` used to get different representations, and now generate the same representation.
- **Doc comments no longer matter.** The original representer kept every comment. For example, `/// Says hello.` followed by `const x = 1;`, and `const x = 1;` on its own, now generate the same representation.
- **Every declaration that holds an `@import` counts as an import, wherever it is.** This covers `const std = @import("std");` and `const print = @import("std").debug.print;`. For example, `const std = @import("std");` followed by `const x = 1;`, and `const x = 1;` on its own, now generate the same representation.
- **Spaces, line breaks and trailing commas no longer matter.** The original representer kept every space within a line. For example, `g(a, b,)` and `g(a, b)` now generate the same representation.
- **Every string is written as its value.** A byte escape such as `"\xff"` keeps its text, and so do characters and multiline strings. For example, `"a\x0Ab"` and `"a\nb"` now generate the same representation, and so do `"\u{41}"` and `"A"`.
- **Every number is written as its value.** For example, `1_000` and `1000` now generate the same representation, and so do `0x1F` and `31`, and `1.50` and `1.5`.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

Zig's parser reads each of these pairs as the same program, so Rosetta gives them one representation.

- An escape in a string and the character it stands for: `"a\x0Ab"` → `"a\nb"`, `"\x41"` → `"A"`, and `"\u{41}"` → `"A"`.
- Number syntax: `1_000` → `1000`, `0x1F` → `31`, `0o17` → `15`, `0b11` → `3`, `1.50` → `1.5` and `1e3` → `1000.0`.
- Brackets that only group: `(a * b) + c` → `a * b + c`.
- A trailing comma after the last item: `g(a, b,)` → `g(a, b)`, `.{ 1, 2, }` → `.{ 1, 2 }`, `f(a: u32, b: u32,)` → `f(a: u32, b: u32)`, and `struct { x: u32, y: u32, }` → `struct { x: u32, y: u32 }`.
