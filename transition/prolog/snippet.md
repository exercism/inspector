# How Rosetta differs from the original snippet extractor for Prolog

This is the Prolog-specific change:

- **The snippet skips the module declaration and the imports at the top of the file.** The original snippet extractor had no rules for Prolog, so it showed them. For example, the snippet for this file used to start at `:- module(leap, [leap/1]).`, and now starts at `leap(Year) :-`. These lines only set up the file, so the snippet starts at the student's own code:
  ```prolog
  :- module(leap, [leap/1]).
  :- use_module(library(lists)).

  leap(Year) :-
      0 is Year mod 4.
  ```

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
