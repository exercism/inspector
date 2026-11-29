Rosetta replaces `exercism/snippet-extractor` for Clojure.
[The README](../README.md#snippet) lists the differences that apply to every language.

- The snippet leaves out each `#_` form, wherever it is. Snippet-extractor kept `#_(two-fer "Bob")` after the function.
