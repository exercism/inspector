# How Rosetta differs from the original snippet extractor for Go

These are the Go-specific changes:

- **The snippet skips the whole of a grouped `import ( ... )`.** The original snippet extractor only skipped the `import (` line, so the snippet started with the packages inside the group. For example, the snippet for this file used to start at `"fmt"`, and now starts at `func F() string {`:
  ```go
  package leap

  import (
  	"fmt"
  	"strings"
  )

  func F() string {
  ```
- **The snippet keeps `//` inside a string.** The original snippet extractor read it as the start of a comment, and cut the rest of the line. For example, `return "http://x"` used to show as `return "http:`, and now shows in full.

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
