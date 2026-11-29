# How Rosetta differs from the original Standard ML representer

Standard ML had no representer of its own, so the track used Basic. These are the Standard ML-specific changes from Basic:

- **Rosetta renames every kind of name the solution defines.** Basic renamed none. Rosetta renames values, functions, operators, the variables in patterns, constructors, exceptions, record labels, types, type variables, structures, signatures, functors and their parameters. For example, `fun isLeap year = year mod 4 = 0` and `fun leap y = y mod 4 = 0` used to get different representations, and now generate the same representation. The constructors and exceptions of the Basis Library, such as `SOME`, `true` and `Fail`, keep their names in patterns.
- **Line breaks, a `;` between declarations and a `|` before the first case of a match make no difference.** For example, `val a = 1;` and `val a = 1` now generate the same representation, and so do `case x of | 0 => 1 | _ => 2` and `case x of 0 => 1 | _ => 2`.
- **Operators are grouped as an SML compiler groups them.** Rosetta uses the Basis Library's precedences and the solution's own `infix`, `infixr` and `nonfix` declarations. For example, `a + (b * c)` and `a + b * c` now generate the same representation, and so do `(f a) b` and `f a b`, and `foldl op+ 0` and `foldl (op +) 0`. With `infix 7 ++` in the solution, `a ++ b * c` and `(a ++ b) * c` generate the same representation too. `op + (a, b)` stays apart from `a + b`.
- **A record pattern that only names a field is the same as the field with its variable**, as SML's parser reads it. For example, `fun f {width} = width` and `fun f {width = width} = width` now generate the same representation.
- **A string is written as its value.** Rosetta reads the `\a`, `\b`, `\t`, `\n`, `\v`, `\f`, `\r`, `\"` and `\\` escapes, and drops the `\ ... \` gaps that let a string go on over several lines. For example, `"ab\   \cd"` and `"abcd"` now generate the same representation. Any other escape keeps its text. A character keeps its text too, so `#"a"` and `"a"` stay apart.
- **An integer stays apart from a real.** `0x1F` and `31` now generate the same representation, and so do `2.50` and `2.5`, but `1` and `1.0` stay apart. A negative number such as `~1` and a word such as `0w1` keep their text.
- **Every `open` makes no difference**, as an import, just as Basic dropped the `open` lines.
- **Every Standard ML solution will get a new representation**, because Standard ML's version goes from Basic's 5 to 6.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

SML's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic kept each of them as it was written.

- A `;` after a top-level declaration, including the last one: `val a = 1;` → `val a = 1`.
- A `|` before the first case of a match: `case x of | 0 => 1 | _ => 2` → `case x of 0 => 1 | _ => 2`.
- Brackets that only group: `(a * b) + c` → `a * b + c`, `fun f (x) = x` → `fun f x = x`, and `(g a) b` → `g a b`.
- Brackets around `op`: `(op +) (1, 2)` → `op + (1, 2)`.
- Number syntax: `0x1F` → `31`, and `2.50` → `2.5`.
- An escape in a string and the character it stands for: `"a\nb"` → the string with a real line break, and a gap `"ab\   \cd"` → `"abcd"`.
- A record field that only names a variable: `fun f {width} = width` → `fun f {width = width} = width`.
