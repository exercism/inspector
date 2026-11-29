# How Rosetta differs from the original snippet extractor for Julia

These are the Julia-specific changes:

- **The snippet skips the `using`, `import` and `export` statements at the top of the file.** The original snippet extractor skipped only the comments above them. This lets the card start with the student's own code. For example, the snippet for this file used to start at `using Dates`, and now starts at `function is_leap_year(y)`:
  ```julia
  using Dates
  export is_leap_year

  function is_leap_year(y)
      y % 4 == 0
  end
  ```
- **The snippet skips the `module` line around the code, and its closing `end`, and shows the code inside.** The original snippet extractor showed both. The module only names the namespace loaded by the tests, so leaving it out gives the card more room for the student's code. For example, the snippet for this file used to start at `module Leap` and end with two `end`s, and now shows only the function:
  ```julia
  module Leap

  function is_leap_year(y)
      y % 4 == 0
  end

  end
  ```

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
