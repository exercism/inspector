# How Rosetta differs from the original snippet extractor for Red

Red has no changes of its own.
The first global change below applies to it. For example, the original snippet extractor kept the comment in `s: "a;b"  ; check`, and the snippet now shows `s: "a;b"`.

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
