# How Rosetta differs from the original snippet extractor for Crystal

Crystal has no changes of its own.
The first global change below applies to it. For example, the original snippet extractor kept the comment in `def self.leap?(year) # check`, and the snippet now shows `def self.leap?(year)`.

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
