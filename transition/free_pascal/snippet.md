Rosetta replaces `exercism/snippet-extractor` for Free Pascal.
[The README](../README.md#snippet) lists the differences that apply to every language.

- The snippet leaves out compiler directives.
- The snippet turns each run of blank lines into one.

## What the snippet leaves out

- The snippet leaves out compiler directives, such as `{$mode ObjFPC}{$H+}`, wherever they are. Snippet-extractor had no rules for Free Pascal, so it kept them.
  For this file, the snippet showed `{$mode ObjFPC}{$H+}` after `unit Leap;`. Now it goes straight to `interface`:
  ```pascal
  unit Leap;

  {$mode ObjFPC}{$H+}

  interface
  ```
- The snippet turns each run of blank lines into one. Snippet-extractor kept the first 15 lines exactly as written, blank lines included.
  For this file, the old snippet kept both blank lines after `unit Leap;`. Now it keeps one:
  ```pascal
  unit Leap;


  interface
  ```
