# How Rosetta differs from the original snippet extractor for 8th

These are the 8th-specific changes:

- **The snippet leaves out every comment, including stack-effect comments.** The original snippet extractor had no rules for 8th, and no lexer knew 8th's comments, so it showed them. If the file doesn't parse, the snippet still keeps its comments.
- **The snippet skips the `needs` lines at the top of the file.** These lines only load libraries, so the snippet now uses its lines for the solution's own code. For example, the snippet for this file used to start at `needs types/set`, and now starts at `: leap?`, without the comments:
  ```8th
  needs types/set

  \ Leap years.
  : leap? \ n -- ?
    dup 4 n:mod 0 n:= ;
  ```
  Now the snippet is:
  ```8th
  : leap?
    dup 4 n:mod 0 n:= ;
  ```

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
