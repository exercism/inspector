# How Rosetta differs from the original snippet extractor for Tcl

These are the Tcl-specific changes:

- **The snippet skips the `package` commands at the top of the file**, up to the first other command. The original snippet extractor had no rules for Tcl, so it showed them. These commands only load packages, so the snippet now starts with the solution's own code. For example, the snippet for this file used to start at `package require Tcl 8.6`, and now starts at `proc isLeap`:
  ```tcl
  package require Tcl 8.6

  proc isLeap {year} {
      expr {$year % 4 == 0}
  }
  ```

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
