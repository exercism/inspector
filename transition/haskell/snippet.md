# How Rosetta differs from the original snippet extractor for Haskell

These are the Haskell-specific changes:

- **The snippet skips the module header and the imports at the top of the file.** The original snippet extractor skipped only the comments and pragmas above them. This lets the card start with the student's own code. For example, the snippet for this file used to start at `module Leap (isLeapYear) where`, and now starts at `isLeapYear :: Integer -> Bool`:
  ```haskell
  {-# LANGUAGE TupleSections #-}
  module Leap (isLeapYear) where

  import Data.List (sort)

  isLeapYear :: Integer -> Bool
  ```

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
