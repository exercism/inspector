Rosetta replaces `exercism/snippet-extractor` for Factor.
[The README](../README.md#snippet) lists the differences that apply to every language.

- The snippet turns each run of blank lines into one.

## What the snippet leaves out

- The snippet turns each run of blank lines into one. Snippet-extractor had no rules for Factor, so it kept the first 15 lines exactly as written, blank lines included.
  For this file, the old snippet kept both blank lines after `IN: leap`. Now it keeps one:
  ```factor
  IN: leap


  : leap-year? ( year -- ? ) dup 100 divisor? 400 4 ? divisor? ;
  ```
