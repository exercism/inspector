Rosetta replaces `exercism/snippet-extractor` for MoonScript.
[The README](../README.md#snippet) lists the differences that apply to every language.

- The snippet skips the `import` lines at the top of the file. Snippet-extractor kept them.
- A `--` inside a string stays. Snippet-extractor cut the line at any `--`.

## What the snippet keeps or leaves out

- The snippet skips the `import` lines at the top of the file. Snippet-extractor kept them.
  For this file, the snippet started at `import concat from table`. Now it starts at `{`:
  ```moonscript
  import concat from table

  {
    two_fer: (name = "you") -> "One for #{name}, one for me."
  }
  ```
- A `--` inside a string stays, with the rest of the line. Snippet-extractor treated any `--` as the start of a comment.
  For this line, the snippet showed `"One for #{name}, one for me `. Now it shows the whole line:
  ```moonscript
  "One for #{name}, one for me -- really"
  ```
