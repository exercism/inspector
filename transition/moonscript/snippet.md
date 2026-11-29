# How Rosetta differs from the original snippet extractor for MoonScript

These are the MoonScript-specific changes:

- **The snippet skips the `import` lines at the top of the file.** The original snippet extractor kept them. For example, the snippet for this file used to start at `import concat from table`, and now starts at `{`. The imports say nothing about the approach, so the snippet now starts at the student's own code:
  ```moonscript
  import concat from table

  {
    two_fer: (name = "you") -> "One for #{name}, one for me."
  }
  ```
- **A `--` inside a string stays.** The original snippet extractor treated any `--` as the start of a comment and cut the line there. For example, the line `"One for #{name}, one for me -- really"` used to show as `"One for #{name}, one for me `, and now shows in full.

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
