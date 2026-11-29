# How Rosetta differs from the original snippet extractor for PureScript

This is the PureScript-specific change:

- **The snippet skips the module header and the imports at the top of the file.** The original snippet extractor had no rules for PureScript, so it showed them. For example, the snippet for this file used to start at `module Leap`, and now starts at `isLeapYear :: Int -> Boolean`. These lines only set up the file, so the snippet starts at the student's own code:
  ```purescript
  module Leap
    ( isLeapYear
    ) where

  import Prelude

  isLeapYear :: Int -> Boolean
  isLeapYear year = mod year 4 == 0
  ```

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
