# How Rosetta differs from the original Rust representer

The original Rust representer parsed the solution with syn, renamed the names it met and printed the result with prettyplease.
These are the Rust-specific changes:

- **Doc comments are dropped with the other comments.** The original representer read them as attributes and printed them. For example, `/// Adds one` above `fn f() {}` used to give a different representation from `fn f() {}` on its own, and now they generate the same representation.
- **A number is written as its value, and keeps its type suffix.** The original representer printed each number as written. For example, `1_000` and `1000` used to get different representations, and now generate the same representation, and so do `0x1F` and `31`. `1000u32` keeps its suffix, so it stays apart from `1000`.
- **A string is written as its value.** The original representer printed each string as written. For example, `r"a\n"` and `"a\\n"` now generate the same representation, and the escapes `\n`, `\r`, `\t`, `\0`, `\\`, `\"`, `\'`, `\x41` and `\u{41}` are read. A byte string or C string stays apart from a string.
- **An assignment at the end of a block is the same with or without its `;`**, because an assignment's value is always `()`. For example, `{ x = 1; }` and `{ x = 1 }` now generate the same representation.
- **A match arm's block that holds one expression is the same as the expression.** For example, `0 => { 1 }` and `0 => 1` now generate the same representation, and so do `0 => {}` and `0 => ()`.
- **A shorthand field is the same as the field written in full**, in values and in patterns. For example, `P { x }` and `P { x: x }` now generate the same representation.
- **An empty statement is dropped.** For example, `let a = 1;;` and `let a = 1;` now generate the same representation.
- **The order of items no longer matters, in a file, an impl, a trait or a module.** We sort the items by their code, with the renamed names left out, and each attribute moves with its item. The original representer sorted only the items of a file and of an impl, and sorted them by their names, so two solutions that named things differently could be sorted differently. For example, `impl S { fn a() -> u8 { 1 } fn b() -> u8 { 2 } }` and `impl S { fn y() -> u8 { 2 } fn z() -> u8 { 1 } }` now generate the same representation.
- **A name in a pattern that starts with a capital letter keeps its name**, because it refers to an enum variant, a struct or a constant, such as `None`, `Ok` in `Ok(v)` or `Less`. We rename it if the solution defines it, such as one of the solution's own enum variants. The original representer kept `Some` and `None`, and renamed every other name in a pattern. For example, `match x { Less => 1, _ => 0 }` and `match x { Greater => 1, _ => 0 }` used to generate the same representation, and now they're different.
- **Every Rust file the student submits counts.** The original representer only read `src/lib.rs`, so a solution that put some of its code in `src/helper.rs` used to generate the same representation as one that didn't have that code at all. Now they're different, because the code in the extra file is part of how the solution works.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

Rust's parser reads each of these pairs as the same program, so Rosetta gives them one representation.

- A raw string and the same string with escapes: `r"a\n"` → `"a\\n"`.
- An escape in a string and the character it stands for: `"\x41"` → `"A"`, and `"\u{41}"` → `"A"`.
- Number syntax: `1_000` → `1000`, `0x1F` → `31`, `1.50` → `1.5`, `1e3` → `1000.0`, `1_000_u32` → `1000u32` and `2.0_f64` → `2.0f64`.
- Brackets that only group: `(a * b) + c` → `a * b + c`.
- A trailing comma after the last item: `[1, 2,]` → `[1, 2]`, `f(a, b,)` → `f(a, b)`, and `struct P { x: u32, }` → `struct P { x: u32 }`.
- An empty statement: `let a = 1;;` → `let a = 1;`.
- A `;` after an assignment at the end of a block: `{ x = 1; }` → `{ x = 1 }`.
- A match arm's block that holds one expression: `0 => { 1 }` → `0 => 1`, and `0 => {}` → `0 => ()`.
- A shorthand field: `P { x }` → `P { x: x }`, in values and in patterns.
