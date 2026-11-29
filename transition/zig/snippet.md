# How Rosetta differs from the original snippet extractor for Zig

These are the Zig-specific changes:

- **The snippet keeps a `const std = @import` line after the first other statement.** The original snippet extractor left out every line that started with `const std = @import`, wherever it was. The snippet now skips it only at the top of the file, and keeps the rest of the code as it was written. For example, the snippet for this file used to leave out `const std = @import("std");`, and now keeps it:
  ```zig
  const limit = 10;
  const std = @import("std");

  pub fn f() u32 {
      return limit;
  }
  ```
- **The snippet keeps a `//` inside a string.** The original snippet extractor cut the line at a `//` with spaces around it, wherever it was. For example, `const url = "a // b";` used to show as `const url = "a`, and now shows in full.

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
