# How Rosetta differs from the original snippet extractor for Java

These are the Java-specific changes:

- **The snippet keeps a `//` or `/*` inside a string, and the rest of its line.** The original snippet extractor took `//` in a string for the start of a comment and cut the line there. For example, the snippet for this file used to show `String url = "http:`, and now shows the whole line:
  ```java
  class Leap {
      boolean isLeapYear(int year) {
          String url = "http://example.com";
          return year % 4 == 0;
      }
  }
  ```

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
