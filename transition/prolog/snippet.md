Rosetta replaces `exercism/snippet-extractor` for Prolog.
[The README](../README.md#snippet) lists the differences that apply to every language.

- The snippet skips the module declaration and the imports at the top of the file. Snippet-extractor had no rules for Prolog, so it showed them.
  For this file, the snippet started at `:- module(leap, [leap/1]).`. Now it starts at `leap(Year) :-`:
  ```prolog
  :- module(leap, [leap/1]).
  :- use_module(library(lists)).

  leap(Year) :-
      0 is Year mod 4.
  ```
