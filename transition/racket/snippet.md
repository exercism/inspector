# How Rosetta differs from the original snippet extractor for Racket

These are the Racket-specific changes:

- **The snippet keeps `;` inside a string.** The original snippet extractor read it as the start of a comment, and cut the rest of the line. For example, `(string-append "a;b" "c")` used to show as `(string-append "a`, and now shows in full.
- **The snippet skips the whole of a `provide` or `require` at the top of the file, even if it runs over several lines.** The original snippet extractor only skipped its first line. For example, the snippet for this file used to start at `other)`, and now starts at `(define (leap-year? year)`:
  ```racket
  #lang racket
  (provide leap-year?
           other)

  (define (leap-year? year)
    (zero? (modulo year 4)))
  ```
- **The snippet keeps a `provide` or `require` further down the file.** The original snippet extractor left out every line that started with `(provide` or `(require`, wherever it was. For example, a `(require racket/string)` between two functions used to be left out, and now shows. A line further down is part of the solution's code, so the snippet shows it.
- **The snippet removes the whole of a form commented out with `#;`.** The original snippet extractor didn't know this kind of comment, and left a `#` in its place. For example, a line holding only `#;(old code)` used to show as `#`, and is now left out.

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
