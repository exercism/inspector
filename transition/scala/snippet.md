# How Rosetta differs from the original snippet extractor for Scala

These are the Scala-specific changes:

- **The snippet skips the whole of a block comment with another block comment inside it**, because Scala's block comments nest. The original snippet extractor stopped the comment at the first `*/`. For example, the snippet for this file used to start at `still a comment */`, and now starts at `object Leap {`:
  ```scala
  /* Leap years.
  /* nested */
  still a comment */
  object Leap {
    def leapYear(year: Int): Boolean = year % 4 == 0
  }
  ```
- **The snippet shows a package clause with a body.** The original snippet extractor skipped the `package` line and every indented line after it, so a solution written inside a package's braces or indentation got an empty snippet. Now the snippet shows the whole package, including its first line. For example, the snippet for this file used to be empty, and now shows all of it:
  ```scala
  package leap {
    object Leap {
      def leapYear(year: Int): Boolean = year % 4 == 0
    }
  }
  ```

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
