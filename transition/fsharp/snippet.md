Rosetta replaces `exercism/snippet-extractor` for F#.
[The README](../README.md#snippet) lists the differences that apply to every language.

- The snippet skips the `module` and `namespace` lines at the top of the file, and shows the code inside them.
- The snippet keeps `//` inside a string.

## What the snippet leaves out

- The snippet skips the `module` and `namespace` declarations at the top of the file, and shows the code inside them. Snippet-extractor kept them.
  For this file, the snippet started at `namespace Exercism`. Now it starts at `let twice x = x * 2`:
  ```fsharp
  namespace Exercism

  module Helpers =
      let twice x = x * 2
  ```

## What the snippet keeps

- The snippet keeps a `//` inside a string. Snippet-extractor read it as the start of a comment, and cut the rest of the line.
  `let url = "https://exercism.org"` became `let url = "https:` in the snippet. Now the snippet shows the whole line.
