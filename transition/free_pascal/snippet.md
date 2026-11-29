# How Rosetta differs from the original snippet extractor for Free Pascal

These are the Free Pascal-specific changes:

- **The snippet leaves out compiler directives**, such as `{$mode ObjFPC}{$H+}`, wherever they are. The original snippet extractor had no rules for Free Pascal, so it kept them. For example, the snippet for this file used to show `{$mode ObjFPC}{$H+}` after `unit Leap;`, and now goes straight to `interface`:
  ```pascal
  unit Leap;

  {$mode ObjFPC}{$H+}

  interface
  ```
- **The snippet turns each run of blank lines into one.** The original snippet extractor kept the first 15 lines exactly as written, blank lines included. For example, the snippet for this file used to keep both blank lines after `unit Leap;`, and now keeps one:
  ```pascal
  unit Leap;


  interface
  ```

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
