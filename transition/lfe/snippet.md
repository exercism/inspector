# How Rosetta differs from the original snippet extractor for Lisp Flavoured Erlang

These are the LFE-specific changes:

- **The snippet skips the `defmodule` form and the `include-lib` forms at the top of the file.** The original snippet extractor only skipped the comments above them. This lets the card start with the student's own code. For example, the snippet for this file used to start at `(defmodule leap`, and now starts at `(defun leap-year (year)`:
  ```lfe
  (defmodule leap
    (export (leap-year 1)))

  (include-lib "lfe/include/clj.lfe")

  (defun leap-year (year)
    (divisible? year 4))
  ```

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
