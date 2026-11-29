# How Rosetta differs from the original snippet extractor for C++

These are the C++-specific changes:

- **The snippet skips the `namespace` line at the top of the file, and its closing brace, and shows the code inside it.** The `namespace` line comes after the `#include`, `#pragma` and `using namespace` lines. The original snippet extractor kept it. The `namespace` line is almost the same in every solution, so the snippet now uses its lines for the solution's own code. For example, the snippet for this file used to start at `namespace leap {`, and now starts at `bool is_leap_year(int year) {`:
  ```cpp
  #include "leap.h"

  namespace leap {
  bool is_leap_year(int year) {
      return year % 4 == 0;
  }
  }
  ```
- **The snippet keeps a `#` or `//` inside a string.** The original snippet extractor cut the line at either one, wherever it was. For example, `return "#" + url("http://x");` used to show as `return "`, and now shows in full.
- **The snippet keeps a `using` line below the top of the file**, such as `using B::B;` inside a class. The original snippet extractor left out every `using` line. That `using` is part of the class's code.

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
