# How Rosetta differs from the original snippet extractor for SQLite

These are the SQLite-specific changes:

- **The snippet keeps a `--` that doesn't start a comment**, such as one inside a string or in a dot command, because only a real comment is removed. The original snippet extractor cut the line at every `--`. For example, the snippet for this file used to show `.import ` and `SELECT 'a`, and now shows both lines in full:
  ```sql
  .import --csv data.csv results
  SELECT 'a--b' AS x;
  ```

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
