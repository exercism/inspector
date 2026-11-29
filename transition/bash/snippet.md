# How Rosetta differs from the original snippet extractor for Bash

These are the Bash-specific changes:

- **The snippet skips the `source` and `.` lines at the top of the file**, up to the first other statement. The original snippet extractor kept them. For example, the snippet for this file used to start at `source ./utils.bash`, and now starts at `main() {`:
  ```bash
  #!/usr/bin/env bash
  source ./utils.bash

  main() {
      die "unknown operation"
  }
  ```
- **The snippet keeps the indented lines straight after the comments at the top of the file.** The original snippet extractor skipped them, as if they continued a comment, so a file indented from its first line of code got an empty snippet. For example, the snippet for this file used to be empty, and now starts at `  main() {`:
  ```bash
  #!/usr/bin/env bash

    main() {
      echo hi
    }
    main "$@"
  ```

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
