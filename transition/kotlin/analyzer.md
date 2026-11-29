Rosetta replaces `exercism/kotlin-analyzer` for Kotlin.
[The README](../README.md#analyzer) lists the differences that apply to every language.
Rosetta analyses two-fer, the only exercise covered by the old analyzer, and gives the old comment keys.
Website-copy has no text for any Kotlin comment, so the keys have no `.md` files yet.

- No comment asks students to leave out the return type, which every solution with the stub's signature got.
- No solution gets the old empty comment for a mentor.
- A solution can get several comments, and every comment is actionable.
- `kotlin.two_fer.wrong_default_value` fires on any default other than "you".
- `kotlin.two_fer.use_condition` fires on a `when` as well as an `if`.

## Comments students no longer get

- No comment asks for the return type to be left out. The track's stub and example solution both declare `: String`, so every student who kept the stub's signature got it.
  `fun twofer(name: String = "you"): String = "One for $name, one for me."` got `kotlin.two_fer.no_inferrence_type`. Now it gets no comment.
- No comment refers the solution to a mentor. The old analyzer gave an empty comment to every solution that passed its other rules and didn't match its one optimal solution.
  `fun twofer(name: String = "you") = "One for $name, one for me.".trim()` got an empty comment. Now it gets no comment.
- `kotlin.general.no_func` and `kotlin.two_fer.no_default_value` are gone, because they only fired on solutions that fail their tests. `kotlin.two_fer.wrong_param` no longer fires on a `twofer` with no parameters, for the same reason.
  `fun twofer() = "One for you, one for me."` on its own got `kotlin.two_fer.wrong_param`. Now it gets no comment.

## Comments that fire differently

- Every comment is actionable.
  `kotlin.two_fer.no_string_template` had no type, so the website showed it as informative. Now it is actionable.
- Each rule gives its comment on its own, so a solution can get several comments. The old analyzer ran its rules in a chain and stopped at the first one that fired.
  This function got only `kotlin.two_fer.no_string_template`. Now it also gets `kotlin.two_fer.no_need_return`:
  ```kotlin
  fun twofer(name: String = "you"): String {
      return "One for " + name + ", one for me."
  }
  ```
- `kotlin.two_fer.wrong_default_value` fires on any default other than the string "you". The old analyzer only compared the first part of a string template, so it accepted a default that starts with "you", and gave `kotlin.two_fer.no_default_value` for a default that isn't a string.
  `fun twofer(name: String = "you$x")` got `kotlin.two_fer.no_inferrence_type`. Now it gets `kotlin.two_fer.wrong_default_value`.
  `const val YOU = "you"` with `fun twofer(name: String = YOU)` got `kotlin.two_fer.no_default_value`. Now it gets `kotlin.two_fer.wrong_default_value`.
- `kotlin.two_fer.use_condition` fires on a `when` as well as an `if`. The old analyzer only looked for `if`.
  This function got an empty comment. Now it gets `kotlin.two_fer.use_condition`:
  ```kotlin
  fun twofer(name: String = "you") = when (name) {
      else -> "One for $name, one for me."
  }
  ```
