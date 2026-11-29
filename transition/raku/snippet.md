# How Rosetta differs from the original snippet extractor for Raku

These are the Raku-specific changes:

- **The snippet skips the `unit` declarations and `use` statements at the top of the file.** The original snippet extractor kept them. For example, the snippet for this file used to start at `unit module Leap;`, and now starts at `sub is-leap-year`. These lines only set up the file, so the snippet starts at the student's own code:
  ```raku
  unit module Leap;
  use v6;

  sub is-leap-year ($year) is export {
      $year %% 4 and $year %% 100 or $year %% 400
  }
  ```
- **The snippet keeps `#` inside a string.** The original snippet extractor read it as the start of a comment, and cut the rest of the line. For example, `say "a # b";` used to show as `say "a`, and now shows in full.
- **The snippet removes every Pod block.** The original snippet extractor only removed `=begin comment` blocks and `=comment` lines. For example, a `=begin pod` block after the code used to show, and is now left out.

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
