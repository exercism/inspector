# How Rosetta differs from the original snippet extractor for Swift

These are the Swift-specific changes:

- **The snippet skips the imports at the top of the file**, up to the first other statement. The original snippet extractor showed them. Imports don't show how the solution works, so the snippet now starts with its own code. For example, the snippet for this file used to start at `import Foundation`, and now starts at `func isLeap`:
  ```swift
  import Foundation

  func isLeap(year: Int) -> Bool {
      year % 4 == 0
  }
  ```
- **The snippet skips the whole of a block comment with another block comment inside it**, because Swift's block comments nest. The original snippet extractor stopped the comment at the first `*/`. For example, the snippet for this file used to start at `still a comment */`, and now starts at `func isLeap`:
  ```swift
  /* Leap years.
  /* nested */
  still a comment */
  func isLeap(year: Int) -> Bool {
      year % 4 == 0
  }
  ```

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
