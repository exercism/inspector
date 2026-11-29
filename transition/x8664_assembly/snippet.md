# How Rosetta differs from the original snippet extractor for x86-64 Assembly

x86-64 Assembly has no changes of its own.
The original snippet extractor had no rules for x86-64 Assembly, so the global changes below apply to it. For example, it used to keep `; Provide your implementation here` and a `; 8 items * 4 bytes` comment at the end of a line, and the snippet now leaves out both.

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
