# How Rosetta differs from the original ARM64 Assembly representer

ARM64 Assembly had no representer of its own, so it used Basic, the token-based representation.
These are the ARM64 Assembly-specific changes from Basic:

- **The names defined by the solution no longer matter.** These are labels, numbered local labels such as `1:` with their references such as `1b` and `2f`, constants defined with `.equ`, `.set`, `.eqv`, `.equiv` or `=`, register aliases defined with `.req`, macros and their parameters. Registers and instructions keep their names. For example, `cbz x0, done` with the label `done:`, and `cbz x0, finish` with the label `finish:`, used to get different representations, and now generate the same representation. So do `1:` with `b.ne 1b`, and `2:` with `b.ne 2b`.
- **A `;` between two statements on one line and a line break are the same.** For example, `mov x0, #1; mov x1, #2` and the two statements on two lines now generate the same representation. The assembler reads both as the end of a statement.
- **The case of mnemonics, registers, shifts, extends, arrangements and conditions no longer matters.** For example, `MOV X0, X1, LSL #2` and `mov x0, x1, lsl #2` now generate the same representation. The assembler ignores their case.
- **An immediate's `#` no longer matters.** For example, `mov x0, #1` and `mov x0, 1` now generate the same representation. The assembler reads the number the same either way.
- **The different ways to define a constant are the same.** `.set`, `.equ` and `=` give one representation for the same constant, and `.global` and `.globl` are the same directive. For example, `.set SIZE, 8` and `.equ SIZE, 8` now generate the same representation. The assembler reads them all as the same definition.
- **A number that starts with `0` is octal**, as the assembler reads it. For example, `mov x0, 010` and `mov x0, 8` now generate the same representation.
- **A character without its closing quote and the character written in full are the same.** For example, `mov x0, 'a` and `mov x0, 'a'` now generate the same representation. A character stays apart from its code, so `mov x0, 'A'` and `mov x0, 65` still get different representations. The assembler reads `'a` as the character `a`.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

The GNU assembler reads each of these pairs as the same program, so Rosetta gives them one representation.

- An immediate with or without its `#`: `mov x0, #1` → `mov x0, 1`, and `ldr x1, [x0, #8]` → `ldr x1, [x0, 8]`.
- The three ways to define a constant: `.set SIZE, 8` → `.equ SIZE, 8`, and `SIZE = 8` → `.equ SIZE, 8`.
- The two spellings of the same directive: `.global main` → `.globl main`.
- The case of mnemonics, registers, shifts, extends, arrangements and conditions: `MOV X0, X1, LSL #2` → `mov x0, x1, lsl #2`, `B.EQ done` → `b.eq done`, and `v0.16B` → `v0.16b`.
- A character with or without its closing quote: `'a` → `'a'`.
- Number syntax: `0x1F` → `31`, `0b101` → `5` and `010` → `8`.
- An escape and the character it stands for: `"a\tb"` → the string with a real tab.
- Brackets that only group: `#(1 << 4)` → `#1 << 4`.
- A `;` and a line break between statements: `mov x0, #1; ret` → the two statements on two lines.
