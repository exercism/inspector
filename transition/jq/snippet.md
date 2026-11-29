Rosetta replaces `exercism/snippet-extractor` for jq.
[The README](../README.md#snippet) lists the differences that apply to every language.

- The snippet skips the `module`, `import` and `include` directives at the top of the file. Snippet-extractor skipped only the comments above them.
  For this file, the snippet started at `module {name: "leap"};`. Now it starts at `.year | (. % 4 == 0)`:
  ```jq
  module {name: "leap"};
  import "lib" as lib;
  include "util";

  .year | (. % 4 == 0)
  ```
