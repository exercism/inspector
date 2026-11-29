Rosetta replaces `exercism/snippet-extractor` for Groovy.
[The README](../README.md#snippet) lists the differences that apply to every language.

## What the snippet leaves out

- The snippet skips the package declaration and the imports at the top of the file. Snippet-extractor had no rules for Groovy, so it showed them.
  For this file, the snippet started at `package leap`. Now it starts at `class Leap {`:
  ```groovy
  package leap

  import java.time.Year

  class Leap {
      static boolean isLeapYear(int y) {
          Year.isLeap(y)
      }
  }
  ```
