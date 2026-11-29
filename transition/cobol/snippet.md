# How Rosetta differs from the original snippet extractor for COBOL

COBOL has no changes of its own.
The original snippet extractor had no rules for COBOL, so the global changes below apply to it. For example, it used to keep a `      * Leap.` comment line and a `*> set x` comment, and the snippet now leaves out both.

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
