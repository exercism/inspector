Rosetta replaces `exercism/snippet-extractor` for CFML.
[The README](../README.md#snippet) lists the differences that apply to every language.

- The snippet skips the `import` statements at the top of the file. Snippet-extractor kept them.
- The snippet keeps a `//` inside a string. Snippet-extractor cut `return "http://example.com";` to `return "http:`.
