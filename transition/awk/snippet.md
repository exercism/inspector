# How Rosetta differs from the original snippet extractor for AWK

These are the AWK-specific changes:

- **The snippet skips the `@include` and `@load` lines at the top of the file**, up to the first other statement. The original snippet extractor kept them. These lines only load libraries, so the snippet now starts at the solution's own code. For example, the snippet for this file used to start at `@load "ordchr"`, and now starts at `BEGIN {`:
  ```awk
  @load "ordchr"

  BEGIN {
      shift = 13
  }
  ```
- **The snippet keeps a `#` inside a string.** The original snippet extractor cut the line at the first `#`, wherever it was. For example, `print "#" $1 ", " $2` used to show as `print "`, and now shows in full.

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
