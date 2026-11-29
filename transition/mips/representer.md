# How Rosetta differs from the original MIPS Assembly representer

MIPS Assembly had no representer of its own, so the track used Basic, which splits the code into tokens line by line and renames nothing.
These are the MIPS-specific changes:

- **Comments and the spaces between operands no longer matter.** Basic kept the comments, because Rouge has no MIPS lexer, and it kept the spaces between tokens. For example, `addi $t0, $zero, 400` and `addi $t0,$zero,400` used to get different representations, and now generate the same representation.
- **Operands split by spaces are the same as operands split by commas**, because the assembler reads them the same way. For example, `addi $t0 $zero 400` and `addi $t0, $zero, 400` now generate the same representation.
- **A macro call is the same with or without empty brackets, and with or without a space before its brackets.** For example, `clear()` and `clear` used to get different representations, and now generate the same representation, and so do `store ('A')` and `store('A')`. The assembler reads each pair as the same call.
- **Labels, `.eqv` constants, macros and the parameters of macros get placeholders.** Registers and instructions keep their names. For example, `loop:` with `j loop` and `again:` with `j again` now generate the same representation. The names a student picks make no difference to how the solution works.
- **We only read `.mips` files.** Basic also read `.asm` and `.s` files, so a solution with no `.mips` file now gets no representation. For example, a solution in `impl.asm` used to get Basic's representation, and is now unrepresentable, with the reason `no_source_files`. The test runner only runs `impl.mips`, so every solution that passes its tests has a `.mips` file.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

The assembler reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic gave each pair two representations.

- Operands split by spaces or by commas: `addi $t0 $zero 400` → `addi $t0, $zero, 400`.
- Number syntax: `0x1F` → `31`, `010` → `8` and `1.50` → `1.5`. The assembler reads a number that starts with `0` as octal.
- An escape and the character it stands for: `"a\n"` → `"a` followed by a line break and `"`. Rosetta reads `\n`, `\t`, `\\` and `\"`, and any other escape keeps its spelling. A character keeps its quotes, so `'A'` and `65` stay apart.
- A space before the brackets of a macro call: `store ('A')` → `store('A')`.
- Brackets after a macro with no arguments: `clear()` → `clear`.
- A space before a label's colon: `loop :` → `loop:`.
