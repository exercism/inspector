# How Rosetta differs from the original snippet extractor for F#

These are the F#-specific changes:

- **The snippet skips the `module` and `namespace` lines at the top of the file, and shows the code inside them.** The original snippet extractor kept them. This lets the card start with the student's own code. For example, the snippet for this file used to start at `namespace Exercism`, and now starts at `let twice x = x * 2`:
  ```fsharp
  namespace Exercism

  module Helpers =
      let twice x = x * 2
  ```
- **The snippet keeps `//` inside a string.** The original snippet extractor read it as the start of a comment, and cut the rest of the line. For example, `let url = "https://exercism.org"` used to show as `let url = "https:`, and now shows in full.

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
