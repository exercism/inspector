Rosetta replaces `exercism/snippet-extractor` for MIPS.
[The README](../README.md#snippet) lists the differences that apply to every language.

- A `#` inside a string or a character stays. Snippet-extractor cut the line at any `#`.
- The snippet removes every `.globl` line. Snippet-extractor kept a `.globl` line straight after a `.text` line.

## What the snippet keeps or leaves out

- A `#` inside a string or a character stays, with the rest of the line. Snippet-extractor treated any `#` as the start of a comment.
  For this file, the snippet showed `hash: .asciiz "` and `li $t0, '`. Now it shows both lines in full:
  ```mips
  .data
  hash: .asciiz "# not a comment"
  .text
  main:
    li $t0, '#'
  ```
- The snippet removes every `.globl` line. Snippet-extractor kept the `.globl` line when it came straight after `.text`.
  For this file, the snippet started at `.globl main`. Now it starts at `main:`:
  ```mips
  .text
  .globl main
  main:
    li $t0, 1
  ```
