# How Rosetta differs from the original snippet extractor for VB.NET

These are the VB.NET-specific changes:

- **The snippet keeps a `'` inside a string.** The original snippet extractor cut the line at the first `'`, wherever it was. For example, `Return "Calm down, I know what I'm doing!"` used to show as `Return "Calm down, I know what I`, and now shows in full.
- **The snippet skips the `Imports` lines at the top of a file that starts with a byte order mark** (an invisible character that some editors add at the start of a file). The original snippet extractor saw the mark before `Imports` and kept the line. For example, the snippet for such a file used to start at `Imports System.Collections.Generic`, and now starts at the first line after the imports.

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
