Rosetta replaces `exercism/snippet-extractor` for Futhark.
[The README](../README.md#snippet) lists the differences that apply to every language.

- The snippet skips the `import` and `open` declarations at the top of the file.
- The snippet keeps ` -- ` inside a string.

## What the snippet leaves out

- The snippet skips the `import` and `open` declarations at the top of the file, up to the first other declaration. Snippet-extractor kept them.
  For this file, the snippet started at `import "lib/github.com/diku-dk/sorts/merge_sort"`. Now it starts at `def sort_scores`:
  ```futhark
  import "lib/github.com/diku-dk/sorts/merge_sort"

  def sort_scores (xs: []i32) = merge_sort (<=) xs
  ```

## What the snippet keeps

- The snippet keeps a ` -- ` inside a string. Snippet-extractor read it as the start of a comment, and cut the rest of the line.
  `def s = "a -- b"` became `def s = "a` in the snippet. Now the snippet shows the whole line.
