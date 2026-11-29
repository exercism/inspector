# How Rosetta differs from the original snippet extractor for Idris

These are the Idris-specific changes:

- **The snippet skips the module header, the imports and the `%default` pragma at the top of the file.** The original snippet extractor had no rules for Idris, so it showed them. This lets the card start with the student's own code. For example, the snippet for this file used to start at `module Leap`, and now starts at `export`:
  ```idris
  module Leap

  import Data.List

  %default total

  export
  isLeap : Int -> Bool
  ```

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
