# How Rosetta differs from the original snippet extractor for GDScript

These are the GDScript-specific changes:

- **The snippet keeps `#` inside a string.** The original snippet extractor read it as the start of a comment, and cut the rest of the line. For example, `return "#%d" % n` used to show as `return "`, and now shows in full.
- **The snippet keeps a triple-quoted string used as a value**, and only leaves out a string that stands alone as a docstring. The original snippet extractor left out every triple-quoted string. For example, `var text = """Line` with `one"""` on the next line used to show as `var text =`, and now shows both lines.
- **The snippet keeps `breakpoint` statements.** The original snippet extractor left them out.

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
