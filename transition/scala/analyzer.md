# How Rosetta differs from the original Scala analyzer

Rosetta analyses two-fer and leap, the two exercises covered by the original analyzer, and gives the original comment keys.
Other exercises no longer get `scala.general.exercise_not_found`, and no solution gets `scala.general.unexpected_exception`, because neither said anything about the solution.
Every other exercise now gets three general comments (see "Every other exercise" below).

## Two-fer

### Changes

Students no longer get these comments:

- `scala.general.failed_parse`, `scala.general.proper_object_name` and `scala.general.proper_function_name`, which only fired on code that fails its tests. Students only see the analysis once their tests pass, so these never reached anyone.

The following comments now fire on more solutions:

- Each rule gives its comment on its own, so a solution can get several of the comments about the default value, the return type and the interpolation. The original analyzer only gave the first of these that the solution was missing. For example, this method used to get only `scala.general.no_return_type`, and now also gets `scala.general.use_string_interpolate`:
  ```scala
  object Twofer:
    def twofer(name: String = "you") = "One for " + name + ", one for me."
  ```

Every comment has changed type to actionable. The original analyzer gave no types, so the website showed every comment as informative.

### Fixes

Students no longer get `scala.general.file_not_found`. The original analyzer only read `src/main/scala/Twofer.scala`, so it gave this comment to a passing solution saved under another name. For example, a solution in `src/main/scala/TwoFerSolution.scala` used to get `scala.general.file_not_found`, and now gets the same comments as it would in `Twofer.scala`.

The following comments now fire on more solutions:

- `scala.general.no_return_type` fires if any `twofer` has no return type. The original analyzer only asked for one `twofer` with the type `String`, so an overload with no type got no comment. For example, this solution used to get `scala.two-fer.no_default_param` and `scala.general.unnecessary_function`, and now also gets `scala.general.no_return_type`:
  ```scala
  object Twofer:
    def twofer() = twofer("you")
    def twofer(name: String): String = s"One for $name, one for me."
  ```
- `scala.two-fer.no_loops` fires for a `while` and a `do while` as well as a `for`. The original analyzer only looked for `for`, although the comment is about any loop. For example, a `twofer` with `while i < 0 do i += 1` in its body used to get no comment, and now gets this one.

## Leap

### Changes

Students no longer get these comments:

- `scala.leap.no_leap_expression`, which compared the solution with 14 fixed shapes of the leap expression, and referred any other shape to a mentor. For example, `def leapYear(year: Int): Boolean = year % 400 == 0 || (year % 4 == 0 && year % 100 != 0)` used to get this comment, and now gets none. It flagged correct solutions written another way, and mentors and representation feedback cover the approach.
- `scala.general.failed_parse`, `scala.general.proper_object_name`, `scala.general.proper_function_name` and leap's `scala.general.unnecessary_function`, which only fired on code that fails its tests.

The following comments now fire on more solutions:

- Each rule gives its comment on its own. The original analyzer dropped its comments on the object, the method and the return type whenever the leap expression had a shape it didn't know and one of `scala.leap.no_conditionals`, `scala.leap.no_loops`, `scala.leap.no_date_api_call`, `scala.general.unnecessary_return`, `scala.general.has_main_function` or `scala.general.do_not_write_to_console` fired. For example, this method used to get only `scala.leap.no_date_api_call`, and now also gets `scala.general.no_return_type`:
  ```scala
  object Leap:
    def leapYear(year: Int) = java.time.LocalDate.of(year, 1, 1).isLeapYear
  ```

Every comment has changed type to actionable, as in two-fer.

### Fixes

- Students no longer get `scala.general.file_not_found` on a passing solution saved under a name other than `Leap.scala`, as in two-fer.
- `scala.general.no_return_type` fires if any `leapYear` has no return type. The original analyzer only asked for one `leapYear` with the type `Boolean`.
- `scala.leap.no_loops` fires for a `while` and a `do while` as well as a `for`.
- `scala.leap.no_date_api_call` fires for `Year` (as in `java.time.Year.isLeap`) and `GregorianCalendar`, as well as `LocalDate`. The comment asks the student to avoid every calendar and date class, but the original analyzer only looked for `LocalDate`.

## Every other exercise

### Changes

Every Scala exercise apart from two-fer and leap now gets three comments, which the original analyzer never gave on these exercises:

- `scala.general.unnecessary_return` (actionable) for a `return`.
- `scala.general.has_main_function` (actionable) for a `main` method.
- `scala.general.do_not_write_to_console` (actionable) for a `println` or `print`.

For example, this bob solution gets `scala.general.unnecessary_return` and `scala.general.do_not_write_to_console`:

```scala
object Bob {
  def response(statement: String): String = {
    println(statement)
    return if (statement.trim.isEmpty) "Fine. Be that way!" else "Whatever."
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
