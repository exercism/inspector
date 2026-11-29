# How Rosetta differs from the original snippet extractor for Lean

These are the Lean-specific changes:

- **The snippet keeps `open` and `end` lines below the top of the file.** It skips the `import`, `open` and `namespace` lines at the top of the file and the `end` lines at the bottom, and keeps the rest. The original snippet extractor removed every line that started with `open` or `end`, wherever it was. For example, the snippet for this file used to leave out `end Helpers` and `open Nat in`, and now shows both:
  ```lean
  namespace Leap

  section Helpers
  def twice (n : Nat) : Nat := n * 2
  end Helpers

  open Nat in
  def leapYear (year : Nat) : Bool := year % 4 == 0

  end Leap
  ```
- **The snippet keeps block comments.** It finds comments with Rouge's Lean lexer, which only knows `--` comments, so `/- -/` comments stay, and a `/-- -/` comment leaves a `/` behind. The original snippet extractor removed both kinds. The snippet works on lines so that it can skip the `end` lines at the bottom of the file, and on lines it can only find the comments known to Rouge. For example, the snippet for this file used to start at `def leapYear`, and now starts with a line holding only `/`:
  ```lean
  /-- Is it a leap year? -/
  def leapYear (year : Nat) : Bool := year % 4 == 0
  ```

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
