# How Rosetta differs from the original snippet extractor for ARM64 Assembly

These are the ARM64 Assembly-specific changes:

- **The snippet leaves out every `//` and `/* */` comment, and every `#` comment at the start of a statement.** The original snippet extractor had no rules for ARM64 Assembly, so it showed the first 15 lines unchanged. For example, the snippet for this file used to start at `// Leap years.` and keep `// the answer`. Now it starts at `.text`, and the `mov` line ends at `#1`:
  ```asm
  // Leap years.
  .text
  .globl leap

  leap:
      mov x0, #1  // the answer
      ret
  ```

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
