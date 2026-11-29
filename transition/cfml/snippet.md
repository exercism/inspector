# How Rosetta differs from the original snippet extractor for CFML

These are the CFML-specific changes:

- **The snippet skips the `import` statements at the top of the file.** The original snippet extractor kept them. They only load components, so the snippet now starts at the solution's own code.
- **The snippet keeps a `//` inside a string.** The original snippet extractor cut the line at the `//`. For example, `return "http://example.com";` used to show as `return "http:`, and now shows in full.

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
