# How Rosetta differs from the original snippet extractor for Kotlin

These are the Kotlin-specific changes:

- **The snippet skips the whole of a block comment with another block comment inside it**, because Kotlin's block comments nest. The original snippet extractor stopped the comment at the first `*/`. For example, the snippet for this file used to start at `still a comment */`, and now starts at `fun f() = 1`:
  ```kotlin
  /* Leap years.
  /* nested */
  still a comment */
  fun f() = 1
  ```

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
