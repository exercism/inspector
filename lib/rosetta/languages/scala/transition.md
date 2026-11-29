# Scala's transition

This file says how the Scala outputs of this service differ from the tools they replace, and why.

## Representation

Scala had no representer of its own, so the track used Basic, which drops comments, imports and formatting and keeps everything else as tokens.
Rosetta parses each solution with tree-sitter instead.
It makes the decisions that apply to every language, which [docs/how-it-works.md](../../../../docs/how-it-works.md) describes, and so it changes these things for the track:

- **Names.** Basic kept every name. Rosetta renames every name the solution defines, wherever it appears, including objects, classes, traits, enums and their cases, types, type parameters, methods, givens, values, variables, parameters and the variables bound by patterns. In a pattern, only a name that starts with a lower-case letter binds a variable, so `case Nil` keeps `Nil`. A name in backticks is the same name without them.
- **Layout.** Basic kept the line breaks and the indentation. Rosetta ignores layout, so a body in braces and the same body after Scala 3's `:` and indentation are the same, and so are `if (a) b` and `if a then b`, and `for (x <- xs)`, `for { x <- xs }` and `for x <- xs`. An indented block that holds one expression is that expression, as Scala's parser reads it.
- **Brackets.** Brackets that only group make no difference, so `(a && b) || c` and `a && b || c` are the same.
- **Strings.** Basic kept each string as written. Rosetta writes each string as its value, so `"""a"""` and `"a"` are the same, and so are `"\u0041"` and `"A"`. A string in triple quotes has no escapes, so `"""\n"""` keeps its backslash. In an interpolated string, `$a` and `${a}` are the same, and each escape keeps its text, because each interpolator reads escapes in its own way.
- **Numbers.** Basic kept each number as written. Rosetta writes each number as its value, so `1_000` and `1000` are the same, and so are `0x1F` and `31`. A `Long`, a `Float` and a `Double` with a suffix keep it, so `1`, `1L`, `1.0f` and `1.0d` stay apart.
- **Errors.** A solution that tree-sitter can't parse still gets Basic's representation, with Scala's version.

## Spellings that share a representation

Scala's parser reads each of these pairs as the same program, so Rosetta gives them the same representation:

- Quote style: `"""a"""` → `"a"`.
- An escape in a string and the character it stands for: `"\u0041"` → `"A"`.
- Number spelling: `1_000` → `1000`, `0x1F` → `31`, `0b101` → `5`, `1.50` → `1.5`, `1.5e3F` → `1500.0f`, `1.5D` → `1.5d` and `0x10l` → `16L`.
- Brackets that only group: `(a * b) + c` → `a * b + c`.
- A trailing comma after the last item: `List(1, 2,)` → `List(1, 2)`.
- A `;` between statements: `val a = 1; a` → the same statements on separate lines.
- A body in braces and a Scala 3 body after `:` with indentation: `object H { def f = x }` → `object H:` with `def f = x` indented below it.
- An indented block of one expression: `def f =` with `x` indented on the next line → `def f = x`.
- An indented `match` and one in braces: `x match` with indented `case` lines → `x match { case ... }`.
- The old and new `if` syntax: `if (x > 1) 1 else 2` → `if x > 1 then 1 else 2`.
- Brackets around a `for`'s enumerators: `for (a <- xs)` → `for { a <- xs }` → `for a <- xs`.
- The Unicode arrow: `a ← xs` → `a <- xs`.
- `with` and `,` between parents: `class A extends B with C` → `class A extends B, C`.
- Backticks around a name: `` `count` `` → `count`.
- Braces around a name in an interpolated string: `s"$name"` → `s"${name}"`.

## Analysis

The analysis replaces the old Scala analyzer (`exercism/scala-analyzer`), for two-fer and leap.
It gives the old comment keys.
Every comment is actionable, because the old analyzer gave no types.
The analysis gives no status, and each rule gives its comment on its own. The old analyzer reported only the first missing "required" item (the object, the method, the default value, the return type and the interpolation), so a solution that lacked several got one comment.

These rules are ported as they were:

- `scala.general.unnecessary_return`: the solution has a `return`.
- `scala.general.has_main_function`: the solution defines a `main`.
- `scala.general.do_not_write_to_console`: the name `println` or `print` appears.
- `scala.general.hard_coded_test_cases` (two-fer): a string is "Alice" or "Bob".
- `scala.general.use_string_interpolate` (two-fer): the solution has no interpolated string.
- `scala.general.unnecessary_function` (two-fer): a `twofer` has no parameters, written with or without the brackets.
- `scala.two-fer.no_default_param`: no parameter of a `twofer` defaults to "you".
- `scala.two-fer.empty_default_param`: a parameter of a `twofer` defaults to "".
- `scala.two-fer.no_conditionals` and `scala.leap.no_conditionals`: the solution has an `if` or a `match`.

These rules are ported with a change:

- `scala.general.no_return_type`: the comment comes if any `twofer` or `leapYear` has no return type. The old analyzer asked for one method with the type `String` or `Boolean`, so an overload with no type got no comment. A passing solution can only declare the right type, so the new rule accepts any type.
- `scala.two-fer.no_loops` and `scala.leap.no_loops`: a `while` and a `do while` count too. The old analyzer only counted `for`, although the comment is about any loop.
- `scala.leap.no_date_api_call`: `Year` (as in `java.time.Year.isLeap`) and `GregorianCalendar` count too. The old analyzer only looked for `LocalDate`, and the comment asks the student to avoid every calendar and date class.

These rules are left out:

- `scala.general.failed_parse`, `scala.general.file_not_found`, `scala.general.proper_object_name` and `scala.general.proper_function_name` only fire on code that fails its tests, or that the analysis can't read. So does leap's `scala.general.unnecessary_function`, because a `leapYear` with no parameters can't pass.
- `scala.general.exercise_not_found` and `scala.general.unexpected_exception` say nothing about the solution.
- `scala.leap.no_leap_expression` compares the solution with 14 fixed shapes of the leap expression, and the old analyzer's approval compares two-fer with 4 fixed solutions.
- Leap's `scala.general.hard_coded_test_cases` was declared, but the old analyzer never gave it.

## Snippet

The snippet replaces snippet-extractor (`exercism/snippet-extractor`).
While Scala used Basic, its snippet found the comments with Scala's lexer and skipped the package clause and imports by the text at the start of each line.
It now reads the solution's syntax tree instead, so it removes every comment wherever it is, and skips the package clause and the imports at the top of the file, up to the first other statement.
It keeps the first 15 lines of the main file, where snippet-extractor kept 10.
