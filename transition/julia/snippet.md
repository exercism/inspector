Rosetta replaces `exercism/snippet-extractor` for Julia.
[The README](../README.md#snippet) lists the differences that apply to every language.

- The snippet skips the `using`, `import` and `export` statements at the top of the file. Snippet-extractor skipped only the comments above them.
  For this file, the snippet started at `using Dates`. Now it starts at `function is_leap_year(y)`:
  ```julia
  using Dates
  export is_leap_year

  function is_leap_year(y)
      y % 4 == 0
  end
  ```
- The snippet skips the `module` line around the code, and its closing `end`, and shows the code inside. Snippet-extractor showed both.
  For this file, the snippet started at `module Leap` and ended with two `end`s. Now it shows only the function:
  ```julia
  module Leap

  function is_leap_year(y)
      y % 4 == 0
  end

  end
  ```
