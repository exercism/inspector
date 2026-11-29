# How Rosetta differs from the original snippet extractor for ABAP

These are the ABAP-specific changes:

- **The snippet keeps the code after a `*` that isn't at the start of a line.** The original snippet extractor cut every line at its first `*`, so it dropped the rest of each multiplication. For example, `clock = clock + minutes * 60.` used to show as `clock = clock + minutes`, and `if lv_char = '*'.` used to show as `if lv_char = '`. Now both show in full.
- **The snippet keeps the code after a `"` inside a string.** The original snippet extractor cut the line at the first `"`, wherever it was. For example, `result = 'He said "hi"'.` used to show as `result = 'He said`, and now shows in full.

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
