Rosetta replaces `exercism/snippet-extractor` for Groovy.
[The README](../README.md#snippet) lists the differences that apply to every language.

- The snippet skips the package declaration and the imports at the top of the file. Snippet-extractor had no rules for Groovy, so a file that starts with `package leap` and `import java.time.Year` showed both lines. Now its snippet starts at the first other statement, such as `class Leap {`.
