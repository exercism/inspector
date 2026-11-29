# How Rosetta differs from the original snippet extractor for Ballerina

Ballerina has no changes of its own.
The original snippet extractor only left out the comments above the first line of code, so the first global change below applies to it. For example, `return 1; // one` inside a function used to keep its comment, and now shows as `return 1;`.

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
