# How Rosetta differs from the original snippet extractor for D

These are the D-specific changes:

- **The snippet skips the module declaration and the imports at the top of the file.** The original snippet extractor had no rules for D, so it showed them. These lines only name the module and load libraries, so the snippet now uses its lines for the solution's own code. For example, the snippet for this file used to start at `module leap;`, and now starts at `bool isLeap(int year)`:
  ```d
  module leap;

  import std.algorithm : any;
  import std.range;

  bool isLeap(int year)
  {
      return year % 4 == 0;
  }
  ```

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
