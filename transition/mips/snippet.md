# How Rosetta differs from the original snippet extractor for MIPS Assembly

These are the MIPS-specific changes:

- **A `#` inside a string or a character stays.** The original snippet extractor treated any `#` as the start of a comment and cut the line there. For example, the snippet for this file used to show `hash: .asciiz "` and `li $t0, '`, and now shows both lines in full:
  ```mips
  .data
  hash: .asciiz "# not a comment"
  .text
  main:
    li $t0, '#'
  ```
- **The snippet removes every `.globl` line.** The original snippet extractor kept a `.globl` line that came straight after `.text`. A `.globl` line only makes a label visible outside the file, so the card now starts at the student's code. For example, the snippet for this file used to start at `.globl main`, and now starts at `main:`:
  ```mips
  .text
  .globl main
  main:
    li $t0, 1
  ```

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
