# How Rosetta differs from the original snippet extractor for Vim script

These are the Vim script-specific changes:

- **The snippet skips `scriptencoding` and `vim9script` at the top of the file**, up to the first other statement. The original snippet extractor kept them. These lines only tell Vim how to read the file, so the snippet now starts with the solution's own code. For example, the snippet for this file used to start at `scriptencoding utf-8`, and now starts at `function! Truncate(phrase) abort`:
  ```vim
  scriptencoding utf-8

  function! Truncate(phrase) abort
    return strcharpart(a:phrase, 0, 5)
  endfunction
  ```
- **The snippet keeps indented code after the comments at the top of the file.** The original snippet extractor read an indented line straight after those comments as part of them, and skipped every indented line up to the first line that wasn't indented. For example, the snippet for this file used to start at `function! Clock(hours) abort`, and now starts at `function s:ToString() dict`:
  ```vim
  " Returns a clock.

    function s:ToString() dict
      return self.hours
    endfunction

  function! Clock(hours) abort
    return {}
  endfunction
  ```

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
