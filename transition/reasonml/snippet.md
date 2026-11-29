# How Rosetta differs from the original snippet extractor for ReasonML

These are the ReasonML-specific changes:

- **The snippet skips the `open` statements at the top of the file.** The original snippet extractor had no rules for ReasonML, so it kept the first 15 lines exactly as written. For example, the snippet for this file used to start at `open Belt;`, and now starts at `let isLeapYear`. The `open` lines only set up names, so the snippet starts at the student's own code:
  ```reason
  open Belt;

  let isLeapYear = year => year mod 4 == 0;
  ```
- **The snippet turns each run of blank lines into one.** For example, two blank lines between `let a = 1;` and `let b = 2;` used to show as two, and now show as one. This leaves more room for code in the snippet's lines.

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
