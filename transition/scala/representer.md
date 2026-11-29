# How Rosetta differs from the original Scala representer

Scala had no representer of its own, so the track used Basic. These are the Scala-specific changes from Basic:

- **Rosetta renames every kind of name the solution defines.** Basic renamed none. Rosetta renames objects, classes, traits, enums and their cases, types, type parameters, methods, givens, values, variables, parameters and the variables bound by patterns. For example, `object Leap { def leapYear(year: Int): Boolean = year % 4 == 0 }` and `object Year { def isLeap(y: Int): Boolean = y % 4 == 0 }` used to get different representations, and now generate the same representation. In a pattern, only a name that starts with a lower-case letter binds a variable, so `case Nil` keeps `Nil`.
- **A name in backticks is the same name without them.** For example, ``val `count` = 1`` and `val count = 1` now generate the same representation.
- **Line breaks and indentation make no difference.** Basic kept the line breaks and the indentation. For example, `object Leap { def f(x: Int) = x }` and `object Leap:` with `def f(x: Int) = x` indented below it used to get different representations, and now generate the same representation.
- **Scala 2 and Scala 3 syntax are the same.** For example, `if (x > 1) 1 else 2` and `if x > 1 then 1 else 2` now generate the same representation, and so do `for (x <- xs)`, `for { x <- xs }` and `for x <- xs`.
- **An indented block that holds one expression is that expression**, as Scala's parser reads it. For example, `def f =` with `x` indented on the next line and `def f = x` now generate the same representation.
- **A string in triple quotes is the same as a string in single quotes with the same value.** For example, `"""a"""` and `"a"` now generate the same representation. A string in triple quotes has no escapes, so `"""\n"""` keeps its backslash.
- **`$a` and `${a}` in an interpolated string are the same.** For example, `s"One for $name"` and `s"One for ${name}"` now generate the same representation. Each escape in an interpolated string keeps its text, because each interpolator reads escapes in its own way.
- **A number with a suffix keeps its type.** `1_000` and `1000` now generate the same representation, and so do `0x1F` and `31`, but `1`, `1L`, `1.0f` and `1.0d` stay apart.
- **Every Scala solution will get a new representation**, because Scala's version goes from Basic's 5 to 6.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

Scala's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic kept each of them as it was written.

- Quote style: `"""a"""` → `"a"`.
- An escape in a string and the character it stands for: `"A"` → `"A"`.
- Number syntax: `1_000` → `1000`, `0x1F` → `31`, `0b101` → `5`, `1.50` → `1.5`, `1.5e3F` → `1500.0f`, `1.5D` → `1.5d` and `0x10l` → `16L`.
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
