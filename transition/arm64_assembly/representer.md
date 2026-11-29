Rosetta replaces Basic, the token-based representation that ARM64 assembly used before, because ARM64 assembly had no representer of its own.
[The README](../README.md#representer) lists the differences that apply to every language.

- The labels, constants, register aliases and macros chosen by the student make no difference.
- Line breaks and the `;` between statements make no difference.
- The case of instructions and registers makes no difference.
- An immediate's `#` and the different ways to define a constant make no difference.

## Solutions that now share a representation

- The names defined by the solution make no difference. These are labels, numbered local labels such as `1:` with their references such as `1b` and `2f`, constants defined with `.equ`, `.set`, `.eqv`, `.equiv` or `=`, register aliases defined with `.req`, macros and their parameters. Registers and instructions keep their names.
  `cbz x0, done` with the label `done:`, and `cbz x0, finish` with the label `finish:`, were two representations. Now they're one.
  `1:` with `b.ne 1b`, and `2:` with `b.ne 2b`, were two representations. Now they're one.
- A `;` between two statements on one line shares a representation with a line break.
  `mov x0, #1; mov x1, #2` and the two statements on two lines were two representations. Now they're one.
- The case of mnemonics, registers, shifts, extends, arrangements and conditions makes no difference.
  `MOV X0, X1, LSL #2` and `mov x0, x1, lsl #2` were two representations. Now they're one.
- An immediate with a `#` shares a representation with the same immediate without it.
  `mov x0, #1` and `mov x0, 1` were two representations. Now they're one.
- `.set`, `.equ` and `=` give one representation for the same constant, and `.global` and `.globl` are the same directive.
  `.set SIZE, 8` and `.equ SIZE, 8` were two representations. Now they're one.
- A number that starts with `0` is octal, as the assembler reads it.
  `mov x0, 010` and `mov x0, 8` were two representations. Now they're one.
- A character without its closing quote shares a representation with the character written in full. A character stays apart from its code.
  `mov x0, 'a` and `mov x0, 'a'` were two representations. Now they're one. `mov x0, 'A'` and `mov x0, 65` are still two.

## Spellings that share a representation

The GNU assembler reads each of these pairs as the same program, so Rosetta gives them one representation.

- An immediate with or without its `#`: `mov x0, #1` → `mov x0, 1`, and `ldr x1, [x0, #8]` → `ldr x1, [x0, 8]`.
- The three ways to define a constant: `.set SIZE, 8` → `.equ SIZE, 8`, and `SIZE = 8` → `.equ SIZE, 8`.
- The two spellings of the same directive: `.global main` → `.globl main`.
- The case of mnemonics, registers, shifts, extends, arrangements and conditions: `MOV X0, X1, LSL #2` → `mov x0, x1, lsl #2`, `B.EQ done` → `b.eq done`, and `v0.16B` → `v0.16b`.
- A character with or without its closing quote: `'a` → `'a'`.
- Number spelling: `0x1F` → `31`, `0b101` → `5` and `010` → `8`.
- An escape and the character it stands for: `"a\tb"` → the string with a real tab.
- Brackets that only group: `#(1 << 4)` → `#1 << 4`.
- A `;` and a line break between statements: `mov x0, #1; ret` → the two statements on two lines.
