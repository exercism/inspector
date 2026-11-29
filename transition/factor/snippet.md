# How Rosetta differs from the original snippet extractor for Factor

These are the Factor-specific changes:

- **The snippet turns each run of blank lines into one.** The original snippet extractor had no rules for Factor, so it kept the first 15 lines exactly as written, blank lines included. This leaves more of the card's 15 lines for code. For example, the snippet for this file used to keep both blank lines after `IN: leap`, and now keeps one:
  ```factor
  IN: leap


  : leap-year? ( year -- ? ) dup 100 divisor? 400 4 ? divisor? ;
  ```

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
