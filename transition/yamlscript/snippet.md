# How Rosetta differs from the original snippet extractor for YAMLScript

YAMLScript has no changes of its own.
The original snippet extractor had no rules for YAMLScript, so the global changes below apply to it. For example, it used to keep a `# Check if array is empty or invalid` comment line, and the snippet now leaves it out.

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
