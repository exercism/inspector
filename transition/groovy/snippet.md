# How Rosetta differs from the original snippet extractor for Groovy

These are the Groovy-specific changes:

- **The snippet skips the package declaration and the imports at the top of the file.** The original snippet extractor had no rules for Groovy, so it showed them. For example, the snippet for a file that starts with `package leap` and `import java.time.Year` used to show both lines, and now starts at the first other statement, such as `class Leap {`. This lets the card start with the student's own code.

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
