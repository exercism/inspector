Rosetta replaces `exercism/snippet-extractor` for Cairo.
[The README](../README.md#snippet) lists the differences that apply to every language.

- The snippet keeps a `//` inside a string.
- The snippet leaves out every line of a `///` doc comment.

## What the snippet keeps

- The snippet keeps a `//` inside a string. Snippet-extractor cut the line at the first `//` followed by a space, wherever it was.
  `"http: // x"` showed as `"http:`. Now it shows in full.

## What the snippet leaves out

- The snippet leaves out every line of a `///` doc comment. Snippet-extractor kept some lines of a doc comment above the first function.
  For this file, the snippet started at `/// Examples:`. Now it starts at `pub fn reverse`:
  ```cairo
  /// Reverse a string.
  ///
  /// Examples:
  /// - "ab" becomes "ba"
  pub fn reverse(s: ByteArray) -> ByteArray {
      s
  }
  ```
