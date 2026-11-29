# How Rosetta differs from the original snippet extractor for jq

These are the jq-specific changes:

- **The snippet skips the `module`, `import` and `include` directives at the top of the file.** The original snippet extractor skipped only the comments above them. This lets the card start with the student's own code. For example, the snippet for this file used to start at `module {name: "leap"};`, and now starts at `.year | (. % 4 == 0)`:
  ```jq
  module {name: "leap"};
  import "lib" as lib;
  include "util";

  .year | (. % 4 == 0)
  ```

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
