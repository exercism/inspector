Rosetta replaces `exercism/snippet-extractor` for Gleam.
[The README](../README.md#snippet) lists the differences that apply to every language.

- The snippet keeps `//` inside a string.

## What the snippet keeps

- The snippet keeps a `//` inside a string. Snippet-extractor read it as the start of a comment, and cut the rest of the line.
  `"https://exercism.org"` became `"https:` in the snippet. Now the snippet shows the whole string.
