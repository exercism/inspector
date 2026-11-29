Rosetta replaces `exercism/snippet-extractor` for Lua.
[The README](../README.md#snippet) lists the differences that apply to every language.

- The snippet keeps a `#!` line at the top of the file. Snippet-extractor skipped it.
  For this file, the snippet started at `local M = {}`. Now it starts at `#!/usr/bin/env lua`:
  ```lua
  #!/usr/bin/env lua
  -- Leap
  local M = {}
  return M
  ```
