# How Rosetta differs from the original snippet extractor for PowerShell

This is the PowerShell-specific change:

- **The snippet skips the `using` statements at the top of the file.** The original snippet extractor had no rules for PowerShell, so it showed them. For example, the snippet for this file used to start at `using namespace System.Text`, and now starts at `Function Get-Leap {`. Like imports in other tracks, these lines say nothing about the approach, so the snippet starts at the student's own code:
  ```powershell
  using namespace System.Text

  Function Get-Leap {
      param([int]$Year)
      $Year % 4 -eq 0
  }
  ```

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
