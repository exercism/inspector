Rosetta replaces `exercism/snippet-extractor` for GDScript.
[The README](../README.md#snippet) lists the differences that apply to every language.

- The snippet keeps a `#` inside a string.
- The snippet keeps a multi-line string that the code uses as a value.
- The snippet keeps `breakpoint` statements.

## What the snippet keeps

- The snippet keeps a `#` inside a string. Snippet-extractor read it as the start of a comment, and cut the rest of the line.
  `return "#%d" % n` became `return "` in the snippet. Now the snippet shows the whole line.
- The snippet keeps a triple-quoted string that the code uses as a value, and only leaves out a string that stands alone as a docstring. Snippet-extractor left out every triple-quoted string.
  `var text = """Line` with `one"""` on the next line became `var text =` in the snippet. Now the snippet shows both lines.
- The snippet keeps `breakpoint` statements. Snippet-extractor left them out.
  A function that starts with `breakpoint` now shows that line in its snippet.
