# How Rosetta differs from the original x86-64 Assembly representer

x86-64 Assembly had no representer of its own, so it used Basic, the token-based representation.
These are the x86-64 Assembly-specific changes from Basic:

- **The names defined by the solution no longer matter.** These are labels (including local labels such as `.loop` and macro labels such as `%%skip`), the names of data and of constants defined with `equ`, names defined with `%define` or `%assign` and the parameters of a `%define`, macros, strucs, and the fields inside a struc. A reference to a field with its struc's name, such as `point.x`, keeps its text. Registers, instructions and names from outside the file, such as `extern printf`, keep their names. For example, `msg db "hi"` followed by `lea rax, [msg]`, and `text db "hi"` followed by `lea rax, [text]`, used to get different representations, and now generate the same representation.
- **A use of a macro is a call to that macro**, so the macro's name gets the same placeholder as its definition. The grammar reads a use of a macro as an instruction. For example, a macro called `twice` used as `twice rax`, and the same macro called `double` used as `double rax`, now generate the same representation.
- **Line breaks and the spaces between tokens no longer matter**, including the spaces inside a preprocessor argument. For example, `%ifidn  __OUTPUT_FORMAT__, elf64` and `%ifidn __OUTPUT_FORMAT__,elf64` now generate the same representation.
- **Every `%include` counts as an import.** For example, `%include "x.inc"` followed by a function, and the same function on its own, now generate the same representation.
- **The case of mnemonics, registers, sizes, prefixes and directives no longer matters**, because NASM ignores it. For example, `MOV RAX, QWORD [RBX]` and `mov rax, qword [rbx]` now generate the same representation.
- **A label before a data or constant definition is the same with or without its colon, and on the same line or the line before.** For example, `msg: db "hi"` and `msg db "hi"` now generate the same representation.
- **Every string is written as its value.** A string in backquotes keeps each of its escapes as it is written. For example, `db 'hi', 0` and `db "hi", 0` now generate the same representation. A character constant stays a string, so `mov rax, 'A'` and `mov rax, 65` get different representations.
- **Every number is written as its value.** For example, `0x1F`, `1Fh`, `$1F` and `31` now generate the same representation.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

NASM reads each of these pairs as the same program, so Rosetta gives them one representation.

- A label before a data or constant definition, with or without its colon, and on the same line or the line before: `msg: db "hi"` → `msg db "hi"`, and `SIZE: equ 8` → `SIZE equ 8`.
- The two names of the section directive: `segment .data` → `section .data`.
- The case of mnemonics, registers, sizes, prefixes and directives: `MOV RAX, QWORD [RBX]` → `mov rax, qword [rbx]`, and `SECTION .text` → `section .text`.
- Single and double quotes: `db 'hi', 0` → `db "hi", 0`.
- Number syntax: `0x1F`, `0h1F`, `$1F` and `1Fh` → `31`, `0b101` and `101b` → `5`, `0o17` and `17q` → `15`, and `1_000` → `1000`.
- Brackets that only group: `(2 * 3) + 1` → `2 * 3 + 1`.
- A trailing comma after the last operand: `pop rax,` → `pop rax`.
- The spaces in a preprocessor argument: `%ifidn  __OUTPUT_FORMAT__, elf64` → `%ifidn __OUTPUT_FORMAT__,elf64`.
