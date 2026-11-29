# How Rosetta differs from the original Java analyzer

Rosetta analyses the same twelve exercises as the original analyzer, with the same comment keys and params: annalyns-infiltration, hamming, lasagna, leap, log-levels, need-for-speed, salary-calculator, secrets, tim-from-marketing, two-fer, wizards-and-warriors and wizards-and-warriors-2.
Every other exercise gets the comments on a `main` method and on printing, as it did with the original analyzer, and now gets `java.general.remove_todo_comments` too (see "Every other exercise" below).

## Every exercise

### Changes

Students no longer get this comment:

- `java.general.feedback_request` asked the student to report wrong feedback. The original analyzer added it whenever it gave any other comment that wasn't celebratory. For example, a two-fer solution that calls `System.out.println(name)` used to get `java.general.avoid_print_statements` and `java.general.feedback_request`, and now gets only `java.general.avoid_print_statements`. We'll use consistent rules in the website for nudges like this.

`java.general.avoid_print_statements` has changed type to actionable. The original analyzer gave it no type, so the website showed it as informative.

### Fixes

The following comments now fire on different solutions:

- `java.general.prefer_string_concatenation` looks for `String.format` and `formatted`. The original analyzer looked for any method with "format" in its name. For example, a two-fer solution that returns `java.text.MessageFormat.format("One for {0}, one for me.", ...)` used to get the comment, and now doesn't. The comment is about `String.format`, and `MessageFormat` is a different tool.
- `java.general.reuse_code` looks for a call to the method by its exact name. The original analyzer accepted any call with the method's name inside its own. For example, a log-levels `reformat` that calls a helper `messageText(logLine)` in place of `message(logLine)` used to get no comment, and now gets `java.general.reuse_code` with `methodToCall: message`.

## Annalyns-infiltration

### Fixes

`java.annalyns-infiltration.avoid_comparison_with_literal` also covers `!=`. For example, `return knightIsAwake != true;` used to get no comment, and now gets this one.

### Regressions

Students no longer get `java.annalyns-infiltration.some_parentheses_are_redundant`, because the analysis's tree drops brackets that only group. For example, `return knightIsAwake || (archerIsAwake && prisonerIsAwake);` used to get the comment, and now doesn't.

## Hamming

### Changes

`java.hamming.must_use_string_char_at_or_code_point_at` and `java.hamming.calculate_distance_in_constructor` are gone, because each one asked for one design and flagged other correct solutions. For example, a solution that stores `leftStrand.toCharArray()` in the constructor and compares `left[i] != right[i]` in `getHammingDistance` used to get `java.hamming.must_use_string_char_at_or_code_point_at`, and now gets no comment.

`java.general.constructor_too_long` and `java.general.method_too_long` now fire on more solutions. They fire for any constructor or method over 20 lines. The original analyzer stopped at `java.hamming.must_use_string_char_at_or_code_point_at` for a solution without `charAt` or `codePointAt`. For example, a 25-line `getHammingDistance` that compares `left[i] != right[i]` used to get only `java.hamming.must_use_string_char_at_or_code_point_at`, and now gets `java.general.method_too_long`.

## Leap

### Fixes

`java.leap.no_built_in_methods` also covers a fully qualified name, such as `java.time.Year`, without an import. For example, `return java.time.Year.isLeap(year);` used to get no comment, and now gets this one.

## Log-levels

### Changes

There are two fewer comments:

- `java.log-levels.use_substring_method_v2` is gone, because it asked for one design and flagged other correct solutions.
- `java.general.avoid_hard_coded_test_cases` is gone. It flagged any method with two strings containing "error", "warning" or "info", and that includes correct solutions. For example, this method used to get the comment, and now gets none:
  ```java
  public static String logLevel(String logLine) {
      if (logLine.startsWith("[ERROR]")) return "error";
      if (logLine.startsWith("[WARNING]")) return "warning";
      return "info";
  }
  ```

## Wizards-and-warriors-2

### Fixes

The analysis asks each `describe` with two or three parameters to call another `describe`. The original analyzer asked for an exact number of calls, and read the parameters' types from their names. For example, a `describe(Character c, Destination d)` that returns `describe(c) + " " + describe(TravelMethod.WALKING)` and the destination's text used to get `java.wizards-and-warriors-2.reuse_code_from_describe_two_params`, and now gets no comment. Two calls reuse the code just as well as the one or three calls that the original analyzer accepted.

## Every other exercise

### Changes

Every Java exercise without its own analysis above now gets `java.general.remove_todo_comments` (actionable) for a `// TODO` comment left from the stub. The original analyzer gave it only in lasagna and wizards-and-warriors. For example, this bob solution now gets it:

```java
class Bob {

    String hey(String input) {
        // TODO: Please implement the hey() method
        return input.isBlank() ? "Fine. Be that way!" : "Whatever.";
    }

}
```

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#analyzer) for full details):

- Comments that only fire on failing code are removed.
- Exemplar celebrations are removed. The website will do these for every track.
- A solution can get several comments. An essential comment ends the analysis.
- Every comment has a type.
- Only the main file is analysed, and a file that doesn't parse gets `parse_error`.
