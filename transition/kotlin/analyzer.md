# How Rosetta differs from the original Kotlin analyzer

Rosetta analyses two-fer, the only exercise covered by the original analyzer, and gives the original comment keys.
Website-copy has no text for any Kotlin comment, so the keys have no `.md` files yet.

## Two-fer

### Changes

Students no longer get these comments:

- `kotlin.two_fer.no_inferrence_type` asked for the return type to be left out. The track's stub and example solution both declare `: String`, so every student who kept the stub's signature got it. For example, `fun twofer(name: String = "you"): String = "One for $name, one for me."` used to get this comment, and now gets none.
- The original analyzer gave an empty comment, which referred the solution to a mentor, to every solution that passed its other rules and didn't match its one optimal solution. For example, `fun twofer(name: String = "you") = "One for $name, one for me.".trim()` used to get an empty comment, and now gets none. The website no longer reads the analysis's status, and the comment flagged correct solutions written another way.
- `kotlin.general.no_func` and `kotlin.two_fer.no_default_value` only fired on solutions that fail their tests, so they're gone. `kotlin.two_fer.wrong_param` no longer fires on a `twofer` with no parameters, for the same reason. For example, `fun twofer() = "One for you, one for me."` on its own used to get `kotlin.two_fer.wrong_param`, and now gets no comment.

The following comments now fire on more solutions:

- Each rule gives its comment on its own, so a solution can get several comments. The original analyzer ran its rules in a chain and stopped at the first one that fired. For example, this function used to get only `kotlin.two_fer.no_string_template`, and now also gets `kotlin.two_fer.no_need_return`:
  ```kotlin
  fun twofer(name: String = "you"): String {
      return "One for " + name + ", one for me."
  }
  ```

Every comment has changed type to actionable. For example, `kotlin.two_fer.no_string_template` had no type, so the website showed it as informative.

### Fixes

The following comments now fire on more solutions:

- `kotlin.two_fer.wrong_default_value` fires on any default other than the string "you". The original analyzer only compared the first part of a string template, so it accepted a default that starts with "you", and gave `kotlin.two_fer.no_default_value` for a default that isn't a string. For example, `fun twofer(name: String = "you$x")` used to get `kotlin.two_fer.no_inferrence_type`, and now gets `kotlin.two_fer.wrong_default_value`. `const val YOU = "you"` with `fun twofer(name: String = YOU)` used to get `kotlin.two_fer.no_default_value`, and now gets `kotlin.two_fer.wrong_default_value`.
- `kotlin.two_fer.use_condition` fires on a `when` as well as an `if`. The original analyzer only looked for `if`. For example, this function used to get an empty comment, and now gets `kotlin.two_fer.use_condition`:
  ```kotlin
  fun twofer(name: String = "you") = when (name) {
      else -> "One for $name, one for me."
  }
  ```

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#analyzer) for full details):

- Comments that only fire on failing code are removed.
- Exemplar celebrations are removed. The website will do these for every track.
- A solution can get several comments. An essential comment ends the analysis.
- Every comment has a type.
- Only the main file is analysed, and a file that doesn't parse gets `parse_error`.
