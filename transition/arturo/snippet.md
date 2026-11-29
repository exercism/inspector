Rosetta replaces `exercism/snippet-extractor` for Arturo.
[The README](../README.md#snippet) lists the differences that apply to every language.

- The snippet keeps a `;` inside a string.

## What the snippet keeps

- The snippet keeps a `;` inside a string. Snippet-extractor cut the line at the first `;`, wherever it was.
  `[home away result]: split.by: ";" line` showed as `[home away result]: split.by: "`. Now it shows in full.
