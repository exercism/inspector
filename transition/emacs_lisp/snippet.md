# How Rosetta differs from the original snippet extractor for Emacs Lisp

There are no Emacs Lisp-specific changes.

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
