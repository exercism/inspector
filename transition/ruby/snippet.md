# How Rosetta differs from the original snippet extractor for Ruby

These are the Ruby-specific changes:

- **The snippet skips every `require_relative` at the top of the file, as well as every `require`.** The original snippet extractor stopped at the first `require_relative`. For example, the snippet for this file used to start at `require_relative "helper"`, and now starts at `class Year`:
  ```ruby
  require "set"
  require_relative "helper"

  class Year
  end
  ```
- **The snippet skips a `require` after a `=begin` comment.** The original snippet extractor skipped the comment, then stopped at the `require`. For example, the snippet for this file used to start at `require "date"`, and now starts at `class Year`:
  ```ruby
  =begin
  Leap years.
  =end
  require "date"

  class Year
  end
  ```

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
