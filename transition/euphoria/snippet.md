Rosetta replaces `exercism/snippet-extractor` for Euphoria.
[The README](../README.md#snippet) lists the differences that apply to every language.

- The snippet keeps the `include` lines after the first other statement. Snippet-extractor left out every `include` line, wherever it was.
  For this file, the snippet had no `include std/io.e` line. Now it shows it above `constant X = 1`:
  ```euphoria
  include std/math.e

  function is_leap(integer y)
    return remainder(y, 4) = 0
  end function

  include std/io.e
  constant X = 1
  ```
- The snippet shows a `public include` line at the top of the file in full. Snippet-extractor left out the `include` and the path, and showed `public` on a line of its own.
  For `public include std/math.e` followed by a function, the snippet started with `public`. Now it starts with `public include std/math.e`.
