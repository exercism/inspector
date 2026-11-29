# How Rosetta differs from the original snippet extractor for Euphoria

These are the Euphoria-specific changes:

- **The snippet keeps the `include` lines after the first other statement.** The original snippet extractor left out every `include` line, wherever it was. The snippet skips only the boilerplate at the top of the file, and shows the rest of the code as the student wrote it. For example, the snippet for this file used to have no `include std/io.e` line, and now shows it above `constant X = 1`:
  ```euphoria
  include std/math.e

  function is_leap(integer y)
    return remainder(y, 4) = 0
  end function

  include std/io.e
  constant X = 1
  ```
- **The snippet shows a `public include` line at the top of the file in full.** The original snippet extractor left out the `include` and the path, and showed `public` on a line of its own. For example, for `public include std/math.e` followed by a function, the snippet used to start with `public`, and now starts with `public include std/math.e`.

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
