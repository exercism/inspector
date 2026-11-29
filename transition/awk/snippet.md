Rosetta replaces `exercism/snippet-extractor` for AWK.
[The README](../README.md#snippet) lists the differences that apply to every language.

- The snippet skips the `@include` and `@load` lines at the top of the file.
- The snippet keeps a `#` inside a string.

## What the snippet leaves out

- The snippet skips the `@include` and `@load` lines at the top of the file, up to the first other statement. Snippet-extractor kept them.
  For this file, the snippet started at `@load "ordchr"`. Now it starts at `BEGIN {`:
  ```awk
  @load "ordchr"

  BEGIN {
      shift = 13
  }
  ```

## What the snippet keeps

- The snippet keeps a `#` inside a string. Snippet-extractor cut the line at the first `#`, wherever it was.
  `print "#" $1 ", " $2` showed as `print "`. Now it shows in full.
