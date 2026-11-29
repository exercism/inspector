Rosetta replaces `exercism/snippet-extractor` for Idris.
[The README](../README.md#snippet) lists the differences that apply to every language.

- The snippet skips the module header, the imports and the `%default` pragma at the top of the file. Snippet-extractor had no rules for Idris, so it showed them.
  For this file, the snippet started at `module Leap`. Now it starts at `export`:
  ```idris
  module Leap

  import Data.List

  %default total

  export
  isLeap : Int -> Bool
  ```
