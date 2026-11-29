# How Rosetta differs from the original snippet extractor for Uiua

These are the Uiua-specific changes:

- **The snippet keeps a `#` inside a string or a character**, because only a real comment is removed. The original snippet extractor cut the line at every `#`. For example, the snippet for this file used to show `Tag ← "` and `Hash ← @`, and now shows both lines in full:
  ```uiua
  Tag ← "#1"
  Hash ← @#
  ```

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
