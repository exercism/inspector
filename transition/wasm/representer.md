# How Rosetta differs from the original WebAssembly representer

The original representer ran wabt's `wat-desugar` over every file and printed the result. `wat-desugar` drops comments and writes folded instructions as plain instructions, but it never renamed anything.

These are the WebAssembly-specific changes:

- **The names defined by the solution no longer matter.** Rosetta renames every `$name` defined by the solution: functions, parameters, locals, globals, memories, tables, types, labels and so on. The original representer kept every name. For example, `(func $f (export "f") (param $a i32) (result i32) (local.get $a))` and the same function written with `$g` and `$x` used to get different representations, and now generate the same representation.
- **An export is written inside the definition it exports.** Rosetta moves each export into its function, memory, global or table, so `(func $f) (export "f" (func $f))` and `(func $f (export "f"))` generate the same representation. `wat-desugar` did the opposite, and wrote each inline export as a separate field.
- **A function type without a name no longer matters, if nothing refers to a type by its number.** `wat-desugar` added such a field for each function's type. For example, `(type (func (param i32)))` followed by `(func (param i32))`, and `(func (param i32))` on its own, generate the same representation.
- **Grouping types in one `param`, `result` or `local` no longer matters.** For example, `(param i32 i64)` and `(param i32) (param i64)` now generate the same representation.
- **Every string is written as its bytes, and every number as its value.** A constant is written as its value in its type. For example, `"a\0a"` and `"a\n"` now generate the same representation, and so do `i32.const 0x1F` and `i32.const 31`, `f32.const 1` and `f32.const 1.0`, and `i32.const 4294967295` and `i32.const -1`.
- **A `(module ...)` around the whole file no longer matters.** For example, a file that holds `(func (export "f"))` on its own, and one that holds `(module (func (export "f")))`, now generate the same representation.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

One of the README's global changes doesn't apply to WebAssembly:

- **WebAssembly's `import` fields stay**, because they say what the module needs from its host. For example, `(module (import "env" "m" (memory 1)) (func $f))` and `(module (func $f))` get different representations.

## Syntactic sugar that generates the same representation

WebAssembly's text format reads each of these pairs as the same module, so Rosetta gives them one representation.

- A folded instruction and the same instructions written in order: `(i32.add (local.get $a) (i32.const 1))` → `local.get $a i32.const 1 i32.add`.
- A folded `if` and a flat one: `(if (result i32) (local.get $a) (then (i32.const 1)) (else (i32.const 2)))` → `local.get $a if (result i32) i32.const 1 else i32.const 2 end`.
- An empty `else`: `(if (local.get $a) (then nop) (else))` → `(if (local.get $a) (then nop))`.
- Several types in one group: `(param i32 i64)` → `(param i32) (param i64)`.
- An export written apart from its definition: `(func $f) (export "f" (func $f))` → `(func $f (export "f"))`.
- A function type without a name that nothing refers to: `(type (func (param i32))) (func (param i32))` → `(func (param i32))`.
- An escape in a string and the bytes it stands for: `"a\0a"` → `"a\n"`, and `"\u{41}"` → `"A"`.
- The `offset` of a segment: `(data (offset (i32.const 0)) "a")` → `(data (i32.const 0) "a")`.
- Number syntax: `1_000` → `1000`, `0x1F` → `31`, `+5` → `5`, `1.50` → `1.5` and `offset=1_000` → `offset=1000`.
- A constant with the same bits: `f32.const 1` → `f32.const 1.0`, and `i32.const 4294967295` → `i32.const -1`.
- A `(module ...)` around the whole file: `(module (func (export "f")))` → `(func (export "f"))`.
