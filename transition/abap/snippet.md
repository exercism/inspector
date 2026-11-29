Rosetta replaces `exercism/snippet-extractor` for ABAP.
[The README](../README.md#snippet) lists the differences that apply to every language.

- The snippet keeps the code after a `*` in a line.
- The snippet keeps the code after a `"` inside a string.

## What the snippet keeps

- The snippet keeps the code after a `*` that is not at the start of a line. Snippet-extractor cut every line at its first `*`, so it dropped the rest of each multiplication.
  `clock = clock + minutes * 60.` showed as `clock = clock + minutes`. Now it shows in full.
  `if lv_char = '*'.` showed as `if lv_char = '`. Now it shows in full.
- The snippet keeps a `"` inside a string. Snippet-extractor cut the line at the first `"`, wherever it was.
  `result = 'He said "hi"'.` showed as `result = 'He said`. Now it shows in full.
