Rosetta replaces `exercism/snippet-extractor` for Ruby.
[The README](../README.md#snippet) lists the differences that apply to every language.

- The snippet skips every `require` and `require_relative` at the top of the file, including after a `=begin` comment.

## What the snippet leaves out

- The snippet skips the `require_relative` statements at the top of the file, as well as the `require` statements. Snippet-extractor stopped at the first `require_relative`.
  For this file, the snippet started at `require_relative "helper"`. Now it starts at `class Year`:
  ```ruby
  require "set"
  require_relative "helper"

  class Year
  end
  ```
- The snippet skips the `require` statements after a `=begin` comment at the top of the file. Snippet-extractor skipped the comment and stopped at the `require`.
  For this file, the snippet started at `require "date"`. Now it starts at `class Year`:
  ```ruby
  =begin
  Leap years.
  =end
  require "date"

  class Year
  end
  ```
