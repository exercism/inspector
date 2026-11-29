Rosetta replaces `exercism/snippet-extractor` for PowerShell.
[The README](../README.md#snippet) lists the differences that apply to every language.

- The snippet skips the `using` statements at the top of the file. Snippet-extractor had no rules for PowerShell, so it showed them.
  For this file, the snippet started at `using namespace System.Text`. Now it starts at `Function Get-Leap {`:
  ```powershell
  using namespace System.Text

  Function Get-Leap {
      param([int]$Year)
      $Year % 4 -eq 0
  }
  ```
