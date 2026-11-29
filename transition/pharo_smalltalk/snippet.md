# How Rosetta differs from the original snippet extractor for Pharo

The original snippet extractor had no rules for Pharo, so it showed the first 15 lines of each solution unchanged.
For Pharo, Rosetta makes only the global changes below. For example, the snippet for a file that starts with the comment `"A comment"` above its `Class {` header used to start at `"A comment"`, and now starts at `Class {`.

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
