Rosetta replaces `exercism/snippet-extractor` for Kotlin.
[The README](../README.md#snippet) lists the differences that apply to every language.

## What the snippet leaves out

- The snippet skips the whole of a block comment with another block comment inside it, because Kotlin's block comments nest. Snippet-extractor stopped the comment at the first `*/`.
  For this file, the snippet started at `still a comment */`. Now it starts at `fun f() = 1`:
  ```kotlin
  /* Leap years.
  /* nested */
  still a comment */
  fun f() = 1
  ```
