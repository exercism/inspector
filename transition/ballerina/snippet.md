Rosetta replaces `exercism/snippet-extractor` for Ballerina.
[The README](../README.md#snippet) lists the differences that apply to every language.

- The snippet leaves out the comments after the first line of code.

Ballerina is one of the tracks where snippet-extractor only left out the comments above the first line of code, so the README's first difference applies to it.
For example, `return 1; // one` inside a function kept its comment. Now the snippet shows `return 1;`.
Ballerina's snippet has no other differences.
