# How Rosetta differs from the original snippet extractor for Arturo

These are the Arturo-specific changes:

- **The snippet keeps a `;` inside a string.** The original snippet extractor cut the line at the first `;`, wherever it was. For example, `[home away result]: split.by: ";" line` used to show as `[home away result]: split.by: "`, and now shows in full.

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
