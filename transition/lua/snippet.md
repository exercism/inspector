# How Rosetta differs from the original snippet extractor for Lua

These are the Lua-specific changes:

- **The snippet keeps a `#!` line at the top of the file.** The original snippet extractor skipped it. Lua's grammar reads the `#!` line as code and not as a comment, so the snippet keeps it. For example, the snippet for this file used to start at `local M = {}`, and now starts at `#!/usr/bin/env lua`:
  ```lua
  #!/usr/bin/env lua
  -- Leap
  local M = {}
  return M
  ```

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
