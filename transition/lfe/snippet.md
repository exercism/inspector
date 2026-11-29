Rosetta replaces `exercism/snippet-extractor` for LFE.
[The README](../README.md#snippet) lists the differences that apply to every language.

- The snippet skips the `defmodule` form and the `include-lib` forms at the top of the file. Snippet-extractor skipped only the comments above them.
  For this file, the snippet started at `(defmodule leap`. Now it starts at `(defun leap-year (year)`:
  ```lfe
  (defmodule leap
    (export (leap-year 1)))

  (include-lib "lfe/include/clj.lfe")

  (defun leap-year (year)
    (divisible? year 4))
  ```
