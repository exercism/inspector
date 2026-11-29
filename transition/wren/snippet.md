# How Rosetta differs from the original snippet extractor for Wren

These are the Wren-specific changes:

- **The snippet skips the imports at the top of the file**, up to the first other statement. The original snippet extractor had no rules for Wren, so it kept them. Imports don't show how the solution works, so the snippet now starts with its own code. For example, the snippet for this file used to start at `import "essentials" for Strings`, and now starts at `class Anagram {`:
  ```wren
  import "essentials" for Strings

  class Anagram {
    static find(subject, candidates) { [] }
  }
  ```

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
