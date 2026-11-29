# How Rosetta differs from the original snippet extractor for Fortran

These are the Fortran-specific changes:

- **The snippet skips the `use` statements at the top of the file.** The original snippet extractor had no rules for Fortran, so it kept them. This lets the card start with the student's own code. For example, the snippet for this file used to start at `use iso_fortran_env`, and now starts at `implicit none`:
  ```fortran
  use iso_fortran_env
  implicit none
  integer :: x
  ```
- **The snippet turns each run of blank lines into one.** The original snippet extractor kept the first 15 lines exactly as written, blank lines included. This leaves more of the card's 15 lines for code. For example, the snippet for this file used to keep both blank lines after `module leap`, and now keeps one:
  ```fortran
  module leap


  contains
  ```

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
