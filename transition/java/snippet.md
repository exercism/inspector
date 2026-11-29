Rosetta replaces `exercism/snippet-extractor` for Java.
[The README](../README.md#snippet) lists the differences that apply to every language.

- The snippet keeps a `//` or `/*` inside a string, and the rest of its line. Snippet-extractor took `//` in a string for the start of a comment and cut the line there.
  For this file, the snippet showed `String url = "http:`. Now it shows the whole line:
  ```java
  class Leap {
      boolean isLeapYear(int year) {
          String url = "http://example.com";
          return year % 4 == 0;
      }
  }
  ```
