Rosetta replaces Basic for MIPS, because MIPS had no representer of its own.
[The README](../README.md#representer) lists the differences that apply to every language.

- Line breaks and the spaces between operands make no difference.
- Operands split by spaces and operands split by commas share a representation.
- `clear()` and `clear` share a representation, and so do `store ('A')` and `store('A')`.
- Rosetta reads only `.mips` files. Basic also read `.asm` and `.s` files.

## Solutions that now share a representation

- Comments and the spaces between operands make no difference. Basic kept the comments, because Rouge has no MIPS lexer, and it kept the spaces between tokens.
  `addi $t0, $zero, 400` and `addi $t0,$zero,400` were two representations. Now they're one.
- Operands split by spaces share a representation with operands split by commas, because the assembler reads them the same way.
  `addi $t0 $zero 400` and `addi $t0, $zero, 400` were two representations. Now they're one.
- A call to a macro is the same with or without a space before its brackets, and with or without empty brackets.
  `clear()` and `clear` were two representations. Now they're one.

## Solutions that no longer get a representation

- Rosetta reads only `.mips` files. Basic also read `.asm` and `.s` files. A solution with no `.mips` file now gets no representation.
  A solution in `impl.asm` had Basic's representation. Now it gets none, with the reason `no_source_files`.

## Other changes

- Labels, `.eqv` constants, macros and the parameters of macros get placeholders. Registers and instructions keep their names.
  `loop:` with `j loop` and `again:` with `j again` get one representation.

## Spellings that share a representation

The assembler reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic gave each pair two representations.

- Operands split by spaces or by commas: `addi $t0 $zero 400` → `addi $t0, $zero, 400`.
- Number spelling: `0x1F` → `31`, `010` → `8` and `1.50` → `1.5`. The assembler reads a number that starts with `0` as octal.
- An escape and the character it stands for: `"a\n"` → `"a` followed by a line break and `"`. Rosetta reads `\n`, `\t`, `\\` and `\"`, and any other escape keeps its spelling. A character keeps its quotes, so `'A'` and `65` stay apart.
- A space before the brackets of a macro call: `store ('A')` → `store('A')`.
- Brackets after a macro with no arguments: `clear()` → `clear`.
- A space before a label's colon: `loop :` → `loop:`.
