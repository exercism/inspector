Rosetta replaces `exercism/snippet-extractor` for CFML.
[The README](../README.md#snippet) lists the differences that apply to every language.

## What the snippet leaves out

- The snippet skips the `import` statements at the top of the file. Snippet-extractor kept them.
  For this file, the snippet started at `import foo.Bar;`. Now it starts at `component {`:
  ```cfml
  import foo.Bar;

  component {
  }
  ```

## What the snippet keeps

- The snippet keeps a `//` inside a string. Snippet-extractor cut the line at the first `//`, wherever it was.
  `return "http://example.com"; // home` showed as `return "http:`. Now it shows as `return "http://example.com";`.
