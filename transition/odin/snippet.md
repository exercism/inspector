# How Rosetta differs from the original snippet extractor for Odin

These are the Odin-specific changes:

- **A `//` inside a string stays.** The original snippet extractor treated any `//` as the start of a comment and cut the line there. For example, the line `URL :: "https://exercism.org" // site` used to show as `URL :: "https:`, and now shows as `URL :: "https://exercism.org"`.

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
