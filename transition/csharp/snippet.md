Rosetta replaces `exercism/snippet-extractor` for C#.
[The README](../README.md#snippet) lists the differences that apply to every language.

- The snippet keeps a `//` inside a string. Snippet-extractor cut `"http://x";` to `"http:`.
- The snippet keeps a line with `using` below the top of the file. Snippet-extractor cut `public static string G() { using var s = new S(); return "a"; }` to `public static string G() {`.
