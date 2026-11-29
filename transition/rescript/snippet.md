# How Rosetta differs from the original snippet extractor for ReScript

These are the ReScript-specific changes:

- **The snippet skips `open!` at the top of the file, as well as `open`.** The original snippet extractor only knew `open`. For example, the snippet for this file used to start at `open! Js`, and now starts at `let isLeapYear`:
  ```rescript
  open Belt
  open! Js

  let isLeapYear = year => mod(year, 4) == 0
  ```
- **The snippet keeps an `open` further down the file.** The original snippet extractor removed every `open` and the rest of its line, wherever it was. For example, `open Array` inside a function used to be left out, and now shows. An `open` inside a function changes which names that code uses, so the snippet shows it.
- **The snippet keeps `//` inside a string.** The original snippet extractor read it as the start of a comment, and cut the rest of the line. For example, `let url = "https://exercism.org"` used to show as `let url = "https:`, and now shows in full.

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
