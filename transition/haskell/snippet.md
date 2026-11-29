Rosetta replaces `exercism/snippet-extractor` for Haskell.
[The README](../README.md#snippet) lists the differences that apply to every language.

- The snippet skips the module header and the imports at the top of the file. Snippet-extractor skipped only the comments and pragmas above them.
  For this file, the snippet started at `module Leap (isLeapYear) where`. Now it starts at `isLeapYear :: Integer -> Bool`:
  ```haskell
  {-# LANGUAGE TupleSections #-}
  module Leap (isLeapYear) where

  import Data.List (sort)

  isLeapYear :: Integer -> Bool
  ```
