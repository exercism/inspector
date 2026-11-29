Rosetta replaces `exercism/snippet-extractor` for D.
[The README](../README.md#snippet) lists the differences that apply to every language.

## What the snippet leaves out

- The snippet skips the module declaration and the imports at the top of the file. Snippet-extractor had no rules for D, so it showed them.
  For this file, the snippet started at `module leap;`. Now it starts at `bool isLeap(int year)`:
  ```d
  module leap;

  import std.algorithm : any;
  import std.range;

  bool isLeap(int year)
  {
      return year % 4 == 0;
  }
  ```
