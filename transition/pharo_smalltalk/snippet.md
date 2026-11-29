Rosetta replaces `exercism/snippet-extractor` for Pharo Smalltalk.
[The README](../README.md#snippet) lists the differences that apply to every language.

- Pharo Smalltalk's snippet has no differences of its own. Snippet-extractor had no rules for Pharo Smalltalk, so it showed the first 15 lines unchanged. Now the snippet leaves out every `"..."` comment, as the README describes, and keeps the rest.
  For a file that starts with the comment `"A comment"` above its `Class {` header, the snippet started at `"A comment"`. Now it starts at `Class {`.
