Rosetta replaces `exercism/snippet-extractor` for Bash.
[The README](../README.md#snippet) lists the differences that apply to every language.

- The snippet skips the `source` lines at the top of the file.
- The snippet keeps indented code straight after the comments at the top of the file.

## What the snippet leaves out

- The snippet skips the `source` and `.` lines at the top of the file, up to the first other statement. Snippet-extractor kept them.
  For this file, the snippet started at `source ./utils.bash`. Now it starts at `main() {`:
  ```bash
  #!/usr/bin/env bash
  source ./utils.bash

  main() {
      die "unknown operation"
  }
  ```

## What the snippet keeps

- The snippet keeps the indented lines straight after the comments at the top of the file. Snippet-extractor skipped them, as if they continued a comment, so a file indented from its first line of code got an empty snippet.
  For this file, the snippet was empty. Now it starts at `  main() {`:
  ```bash
  #!/usr/bin/env bash

    main() {
      echo hi
    }
    main "$@"
  ```
