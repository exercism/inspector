Rosetta replaces `exercism/snippet-extractor` for PureScript.
[The README](../README.md#snippet) lists the differences that apply to every language.

- The snippet skips the module header and the imports at the top of the file. Snippet-extractor had no rules for PureScript, so it showed them.
  For this file, the snippet started at `module Leap`. Now it starts at `isLeapYear :: Int -> Boolean`:
  ```purescript
  module Leap
    ( isLeapYear
    ) where

  import Prelude

  isLeapYear :: Int -> Boolean
  isLeapYear year = mod year 4 == 0
  ```
