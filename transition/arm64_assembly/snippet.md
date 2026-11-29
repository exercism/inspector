Rosetta replaces `exercism/snippet-extractor` for ARM64 assembly.
[The README](../README.md#snippet) lists the differences that apply to every language.

- The snippet leaves out every comment.

## What the snippet leaves out

- The snippet leaves out every `//` and `/* */` comment, and every `#` comment at the start of a statement. Snippet-extractor had no rules for ARM64 assembly, so it showed the first 15 lines unchanged.
  For this file, the snippet started at `// Leap years.` and kept `// the answer`. Now it starts at `.text`, and the `mov` line ends at `#1`:
  ```asm
  // Leap years.
  .text
  .globl leap

  leap:
      mov x0, #1  // the answer
      ret
  ```
