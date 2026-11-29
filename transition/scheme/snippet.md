# How Rosetta differs from the original snippet extractor for Scheme

These are the Scheme-specific changes:

- **The snippet skips the `import`, `use-modules` and `define-module` forms at the top of the file**, up to the first other form. The original snippet extractor showed them. These forms only load and export code, so the snippet now starts with the solution's own code. For example, the snippet for this file used to start at `(define-module (leap)`, and now starts at `(define (leap? year)`:
  ```scheme
  (define-module (leap)
    #:export (leap?))
  (use-modules (srfi srfi-1))

  (define (leap? year)
    (zero? (modulo year 4)))
  ```
- **The snippet removes a datum commented out with `#;`.** The original snippet extractor read the `;` as the start of a line comment, so it kept the `#` and cut the rest of the line. For example, the line `  #;(display year)` used to show as `  #`, and is now left out.
- **The snippet keeps a `;` inside a string**, because only a real comment is removed. The original snippet extractor cut the line at the `;`. For example, `(define sep "a;b")` used to show as `(define sep "a`, and now shows in full.
- **The snippet skips the whole of a block comment with another block comment inside it**, because Scheme's block comments nest. The original snippet extractor stopped the comment at the first `|#`. For example, the snippet for this file used to start at `still a comment |#`, and now starts at `(define (leap? year)`:
  ```scheme
  #| Leap years.
  #| nested |#
  still a comment |#
  (define (leap? year)
    (zero? (modulo year 4)))
  ```

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
