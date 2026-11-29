# How Rosetta differs from the original snippet extractor for Roc

These are the Roc-specific changes:

- **The snippet skips the whole of the `module` header and each `import`, even if they run over several lines.** The original snippet extractor only skipped their first lines. For example, the snippet for this file used to start at `is_leap_year,`, and now starts at `is_leap_year = |year|`:
  ```roc
  module [
      is_leap_year,
  ]

  import Helpers exposing [
      divides,
  ]

  is_leap_year = |year|
      divides(year, 4)
  ```
- **The snippet keeps `#` inside a string.** The original snippet extractor read it as the start of a comment, and cut the rest of the line. For example, `tag = "#1"` used to show as `tag = "`, and now shows in full.

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
