# How Rosetta differs from the original snippet extractor for Clojure

These are the Clojure-specific changes:

- **The snippet leaves out each `#_` form, wherever it is.** The original snippet extractor kept them. For example, a two-fer snippet used to keep `#_(two-fer "Bob")` after the function, and now ends at the function.

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
