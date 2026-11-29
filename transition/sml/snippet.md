# How Rosetta differs from the original snippet extractor for Standard ML

These are the Standard ML-specific changes:

- **The snippet skips the `open` declarations at the top of the file**, up to the first other declaration. The original snippet extractor had no rules for Standard ML, so it showed them. Imports don't show how the solution works, so the snippet now starts with its own code. For example, the snippet for this file used to start at `(* Leap years. *)` and `open Int`, and now starts at `fun isLeap year`:
  ```sml
  (* Leap years. *)
  open Int

  fun isLeap year = year mod 4 = 0
  ```

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
