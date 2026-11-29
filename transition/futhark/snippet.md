# How Rosetta differs from the original snippet extractor for Futhark

These are the Futhark-specific changes:

- **The snippet skips the `import` and `open` declarations at the top of the file.** The original snippet extractor kept them. This lets the card start with the student's own code. For example, the snippet for this file used to start at `import "lib/github.com/diku-dk/sorts/merge_sort"`, and now starts at `def sort_scores`:
  ```futhark
  import "lib/github.com/diku-dk/sorts/merge_sort"

  def sort_scores (xs: []i32) = merge_sort (<=) xs
  ```
- **The snippet keeps ` -- ` inside a string.** The original snippet extractor read it as the start of a comment, and cut the rest of the line. For example, `def s = "a -- b"` used to show as `def s = "a`, and now shows in full.

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
