# How Rosetta differs from the original snippet extractor for Gleam

This is the Gleam-specific change:

- **The snippet keeps `//` inside a string.** The original snippet extractor read it as the start of a comment, and cut the rest of the line. For example, `"https://exercism.org"` used to show as `"https:`, and now shows in full.

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
