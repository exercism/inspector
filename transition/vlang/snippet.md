# How Rosetta differs from the original snippet extractor for V

These are the V-specific changes:

- **The snippet skips the module clause and the imports at the top of the file**, up to the first other statement. The original snippet extractor had no rules for V, so it kept them. These lines don't show how the solution works, so the snippet now starts with its own code. For example, the snippet for this file used to start at `module main`, and now starts at `fn is_armstrong_number(n u32) bool {`:
  ```v
  module main

  import math { powi }
  import arrays { sum }

  fn is_armstrong_number(n u32) bool {
  	return n == 0
  }
  ```

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
