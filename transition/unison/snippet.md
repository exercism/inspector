# How Rosetta differs from the original snippet extractor for Unison

These are the Unison-specific changes:

- **The snippet keeps a `use` clause inside a definition.** The original snippet extractor left out every line that started with `use`, wherever it was. The snippet now skips only the `use` clauses at the top of the file, up to the first other statement, and keeps the rest of the code as it was written. For example, the snippet for this file used to leave out `use Nat +`, and now keeps it:
  ```unison
  use List map

  foo xs =
    use Nat +
    map (x -> x + 1) xs
  ```
- **The snippet leaves out a `---` line and everything after it.** Unison ignores that part of the file. The original snippet extractor kept it. For example, a solution that ends with a `---` line followed by `test> check (isArmstrongNumber 9)` used to show both lines, and now shows neither.
- **The snippet keeps a `--` inside a string.** The original snippet extractor cut the line at a `--` with spaces around it, wherever it was. For example, `x = "a -- b"` used to show as `x = "a`, and now shows in full.

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
