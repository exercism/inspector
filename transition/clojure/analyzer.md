# How Rosetta differs from the original Clojure analyzer

Rosetta has no Clojure analysis, so students no longer get any comments on their Clojure solutions.
The original analyzer passed on clj-kondo's findings as comments. For example, a two-fer with an unused parameter used to get the actionable comment `unused binding name at [5 5]`, and now gets no comment. Students can run clj-kondo themselves.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#analyzer) for full details):

- Linter output is no longer passed on.
- Exercises without an analysis get no comments, and a track with no analysis at all returns the error `not_supported`.
