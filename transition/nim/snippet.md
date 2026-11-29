# How Rosetta differs from the original snippet extractor for Nim

These are the Nim-specific changes:

- **A `#` inside a string stays.** The original snippet extractor treated any `#` as the start of a comment and cut the line there. For example, in this file, the snippet used to show the second line as `"`, and now shows `"#" & s.toUpperAscii`:
  ```nim
  proc tag*(s: string): string =
    "#" & s.toUpperAscii
  ```
- **The snippet skips `import`, `from`, `include` and `export` statements only at the top of the file.** The original snippet extractor removed every line that started with one of these words, wherever it was. For example, the snippet for this file used to end at the `proc` line, and now ends with `export math`. A line further down is part of the solution's code, so the snippet shows it:
  ```nim
  import math

  proc root*(x: float): float = sqrt(x)

  export math
  ```

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
