Rosetta replaces `exercism/snippet-extractor` for Lean.
[The README](../README.md#snippet) lists the differences that apply to every language.

- The snippet keeps `open` and `end` lines below the top of the file. Snippet-extractor removed them wherever they were.
- The snippet keeps block comments, `/- -/` and `/-- -/`. Snippet-extractor removed them.

## What the snippet keeps

- The snippet skips the `import`, `open` and `namespace` lines at the top of the file, and the `end` lines at the bottom. Below the top, an `open` line and an `end` line stay. Snippet-extractor removed every line that started with `open` or `end`, wherever it was.
  For this file, the snippet had no `end Helpers` and no `open Nat in`. Now it shows both:
  ```lean
  namespace Leap

  section Helpers
  def twice (n : Nat) : Nat := n * 2
  end Helpers

  open Nat in
  def leapYear (year : Nat) : Bool := year % 4 == 0

  end Leap
  ```
- The snippet keeps block comments. It finds comments with Rouge's Lean lexer, which only knows `--` comments, and it leaves a `/` behind from a `/-- -/` comment. Snippet-extractor removed both kinds of block comment.
  For this file, the snippet started at `def leapYear`. Now it starts with `/`:
  ```lean
  /-- Is it a leap year? -/
  def leapYear (year : Nat) : Bool := year % 4 == 0
  ```
