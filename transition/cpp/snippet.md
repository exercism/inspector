Rosetta replaces `exercism/snippet-extractor` for C++.
[The README](../README.md#snippet) lists the differences that apply to every language.

- The snippet skips a `namespace` line at the top of the file, and shows the code inside it.
- The snippet keeps a `#` or `//` inside a string, and a `using` line inside a class.

## What the snippet leaves out

- The snippet skips the `namespace` line at the top of the file, after the `#include`, `#pragma` and `using namespace` lines, and its closing brace. Snippet-extractor kept them.
  For this file, the snippet started at `namespace leap {`. Now it starts at `bool is_leap_year(int year) {`:
  ```cpp
  #include "leap.h"

  namespace leap {
  bool is_leap_year(int year) {
      return year % 4 == 0;
  }
  }
  ```

## What the snippet keeps

- The snippet keeps a `#` or `//` inside a string. Snippet-extractor cut the line at either one, wherever it was.
  `return "#" + url("http://x");` showed as `return "`. Now it shows in full.
- The snippet keeps a `using` line below the top of the file, such as `using B::B;` inside a class. Snippet-extractor left out every `using` line.
