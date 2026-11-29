# How Rosetta differs from the original snippet extractor for CoffeeScript

CoffeeScript has no changes of its own.
The original snippet extractor had no rules for CoffeeScript, so the global changes below apply to it. For example, it used to keep `#` comments and `###` block comments, and the snippet now leaves out both.

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
