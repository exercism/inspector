# How Rosetta differs from the original snippet extractor for Cairo

These are the Cairo-specific changes:

- **The snippet keeps a `//` inside a string.** The original snippet extractor cut the line at the first `//` followed by a space, wherever it was. For example, `"http: // x"` used to show as `"http:`, and now shows in full.
- **The snippet leaves out every line of a `///` doc comment.** The original snippet extractor kept some lines of a doc comment above the first function. For example, the snippet for this file used to start at `/// Examples:`, and now starts at `pub fn reverse`:
  ```cairo
  /// Reverse a string.
  ///
  /// Examples:
  /// - "ab" becomes "ba"
  pub fn reverse(s: ByteArray) -> ByteArray {
      s
  }
  ```

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
