# How Rosetta differs from the original VB.NET representer

VB.NET had no representer of its own, so it used Basic, the token-based representation.
These are the VB.NET-specific changes from Basic:

- **The names defined by the solution no longer matter.** These are namespaces, modules, classes, structures, interfaces, enums and their members, delegates and type parameters, methods, properties and events, fields, local variables and parameters, the variables of `For`, `For Each` and `Catch`, the variables of queries, and labels. For example, `Dim total = a + b` followed by `Return total`, and `Dim sum = a + b` followed by `Return sum`, used to get different representations, and now generate the same representation.
- **The case of names and keywords no longer matters**, because VB.NET ignores it. Rosetta writes every name in lower case, and every keyword in one spelling. Strings keep their case. For example, `RETURN Total` and `return total` now generate the same representation.
- **Line continuations, a `:` between statements and the `End` lines that close blocks no longer matter.** For example, `Dim x = 1 : Return x` on one line and the same two statements on two lines now generate the same representation. So do `Return a + _` with `b` on the next line, and `Return a + b`.
- **The keywords that VB.NET's parser reads as optional no longer matter.** These are the `Then` of an `If`, the space in `Else If`, the `Case` of `Select Case`, and the variable after a loop's `Next`. For example, `Next i` and `Next` now generate the same representation.
- **Brackets around a whole argument still make a difference**, because VB.NET passes `G((a))` by value even to a `ByRef` parameter. So `G((a))` and `G(a)` get different representations.
- **Every string is written as its value.** A doubled quote is one quote, so `"say ""hi"""` holds `say "hi"`. Typographic quotes are plain double quotes, and `{{` and `}}` in an interpolated string are braces. For example, `Return “a”` and `Return "a"` now generate the same representation. A character such as `"a"c` stays apart from the string `"a"`, because VB.NET gives them different types.
- **Every number is written as its value.** For example, `&H1F` and `31` now generate the same representation, and so do `1_000` and `1000`, and `.5` and `0.5`. A hexadecimal, octal or binary integer keeps the type VB.NET gives it, so `&HFFFFFFFF` (the Integer -1) and the Long `4294967295` get different representations. A floating-point number keeps its type character, so `8D` (a Decimal) and `8.0` (a Double) get different representations.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

VB.NET's parser reads each of these pairs as the same program, so Rosetta gives them one representation.

- Keyword case: `RETURN True` → `Return True`.
- Name case: `Total = SUM(Values)` → `total = sum(values)`.
- A name in square brackets: `[Total]` → `total`.
- `Then` after an `If` condition: `If a Then` → `If a`.
- `Else If` and `ElseIf`: `Else If a` → `ElseIf a`.
- `Select Case` and `Select`: `Select Case x` → `Select x`.
- The variable after `Next`: `Next i` → `Next`.
- The case of a number's letters: `&h1f` → `&H1F`, and `10l` → `10L`.
- A typographic quote and a plain double quote: `“a”` → `"a"`.
- Number syntax: `1_000` → `1000`, `&H1F` → `31`, `&B11` → `3`, `1.50` → `1.5`, `.5` → `0.5` and `1E3` → `1000.0`.
- Brackets that only group: `(a * b) + c` → `a * b + c`.
- A line continuation: `a + _` with `b` on the next line → `a + b`.
- A `:` between statements: `Dim x = 1 : Return x` → the two statements on two lines.
