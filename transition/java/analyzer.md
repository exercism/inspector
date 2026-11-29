Rosetta replaces `exercism/java-analyzer` for Java.
[The README](../README.md#analyzer) lists the differences that apply to every language.

- Rosetta analyses the same twelve exercises as the old analyzer, with the same comment keys and params.
- The comments on a `main` method and on printing come only in those twelve exercises.
- No solution gets `java.general.feedback_request`.
- Five comments that asked for one design, or needed line numbers, are gone.
- `java.general.avoid_print_statements` is now actionable.

Rosetta analyses annalyns-infiltration, hamming, lasagna, leap, log-levels, need-for-speed, salary-calculator, secrets, tim-from-marketing, two-fer, wizards-and-warriors and wizards-and-warriors-2.

## Comments students no longer get

- The analysis checks for a `main` method and for printing in the twelve exercises above. The old analyzer checked for them in every exercise.
  A bob solution with `public static void main(String[] args)` got `java.general.do_not_use_main_method`. Now it gets no comment.
- No solution gets `java.general.feedback_request`, which asked the student to report wrong feedback. The old analyzer added it whenever it gave any other comment that wasn't celebratory.
  A two-fer solution that calls `System.out.println(name)` got `java.general.avoid_print_statements` and `java.general.feedback_request`. Now it gets only `java.general.avoid_print_statements`.
- Hamming gives no `java.hamming.must_use_string_char_at_or_code_point_at` or `java.hamming.calculate_distance_in_constructor`, and log-levels gives no `java.log-levels.use_substring_method_v2`. Each one asked for one design and flagged other correct solutions.
  A hamming solution that stores `leftStrand.toCharArray()` in the constructor and compares `left[i] != right[i]` in `getHammingDistance` got `java.hamming.must_use_string_char_at_or_code_point_at`. Now it gets no comment.
- Hamming gives no `java.general.constructor_too_long` or `java.general.method_too_long`, because the analysis's tree has no line numbers.
  A `getHammingDistance` over 20 lines long got `java.general.method_too_long`. Now it gets no comment.
- Log-levels gives no `java.general.avoid_hard_coded_test_cases`. The old check flagged any method with two strings containing "error", "warning" or "info", and that includes correct solutions.
  This method got `java.general.avoid_hard_coded_test_cases`. Now it gets no comment:
  ```java
  public static String logLevel(String logLine) {
      if (logLine.startsWith("[ERROR]")) return "error";
      if (logLine.startsWith("[WARNING]")) return "warning";
      return "info";
  }
  ```
- Annalyns-infiltration gives no `java.annalyns-infiltration.some_parentheses_are_redundant`, because the analysis's tree drops brackets that only group.
  `return knightIsAwake || (archerIsAwake && prisonerIsAwake);` got `java.annalyns-infiltration.some_parentheses_are_redundant`. Now it gets no comment.

## Comments that fire differently

- `java.general.avoid_print_statements` is actionable. The old analyzer gave it no type, so the website showed it as informative.
  A two-fer solution that calls `System.out.println(name)` gets it as actionable.
- Annalyns-infiltration's `java.annalyns-infiltration.avoid_comparison_with_literal` also covers `!=`.
  `return knightIsAwake != true;` got no comment. Now it gets `java.annalyns-infiltration.avoid_comparison_with_literal`.
- Leap's `java.leap.no_built_in_methods` also covers a fully qualified name, such as `java.time.Year`, without an import.
  `return java.time.Year.isLeap(year);` got no comment. Now it gets `java.leap.no_built_in_methods`.
- Wizards-and-warriors-2 asks each `describe` with two or three parameters to call another `describe`. The old analyzer asked for an exact number of calls, and read the parameters' types from their names.
  A `describe(Character c, Destination d)` that returns `describe(c) + " " + describe(TravelMethod.WALKING)` and the destination's text got `java.wizards-and-warriors-2.reuse_code_from_describe_two_params`. Now it gets no comment.
- `java.general.prefer_string_concatenation` looks for `String.format` and `formatted`. The old analyzer looked for any method with "format" in its name.
  A two-fer solution that returns `java.text.MessageFormat.format("One for {0}, one for me.", ...)` got `java.general.prefer_string_concatenation`. Now it gets no comment.
- `java.general.reuse_code` looks for a call to the method by its exact name. The old analyzer accepted any call with the method's name inside its own.
  A log-levels `reformat` that calls a helper `messageText(logLine)` in place of `message(logLine)` got no comment. Now it gets `java.general.reuse_code` with `methodToCall: message`.
