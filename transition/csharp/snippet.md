# How Rosetta differs from the original snippet extractor for C#

These are the C#-specific changes:

- **The snippet keeps a `//` inside a string.** The original snippet extractor cut the line at the `//`. For example, `"http://x";` used to show as `"http:`, and now shows in full.
- **The snippet keeps a line with `using` below the top of the file.** The original snippet extractor cut the line at the `using`. For example, `public static string G() { using var s = new S(); return "a"; }` used to show as `public static string G() {`, and now shows in full.

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
