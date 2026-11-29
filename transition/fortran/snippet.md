Rosetta replaces `exercism/snippet-extractor` for Fortran.
[The README](../README.md#snippet) lists the differences that apply to every language.

- The snippet skips the `use` statements at the top of the file.
- The snippet turns each run of blank lines into one.

## What the snippet leaves out

- The snippet skips the `use` statements at the top of the file, up to the first other statement. Snippet-extractor had no rules for Fortran, so it kept them.
  For this file, the snippet started at `use iso_fortran_env`. Now it starts at `implicit none`:
  ```fortran
  use iso_fortran_env
  implicit none
  integer :: x
  ```
- The snippet turns each run of blank lines into one. Snippet-extractor kept the first 15 lines exactly as written, blank lines included.
  For this file, the old snippet kept both blank lines after `module leap`. Now it keeps one:
  ```fortran
  module leap


  contains
  ```
