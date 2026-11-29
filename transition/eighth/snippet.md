Rosetta replaces `exercism/snippet-extractor` for 8th.
[The README](../README.md#snippet) lists the differences that apply to every language.

- The snippet leaves out every comment, including stack-effect comments. Snippet-extractor had no rules for 8th, and no lexer knew 8th's comments, so it showed them. If the file doesn't parse, the snippet still keeps its comments.
- The snippet skips the `needs` lines at the top of the file.

For this file, the snippet started at `needs types/set`. Now it starts at `: leap?`, and the comments are gone:

```8th
needs types/set

\ Leap years.
: leap? \ n -- ?
  dup 4 n:mod 0 n:= ;
```

Now the snippet is:

```8th
: leap?
  dup 4 n:mod 0 n:= ;
```
