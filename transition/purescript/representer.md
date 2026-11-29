# How Rosetta differs from the original PureScript representer

PureScript had no representer of its own, so it used Basic, which splits the code into tokens and renames nothing.
These are the PureScript-specific changes:

- **The names chosen by the student no longer matter.** Rosetta renames the module, functions, operators, values, parameters, the variables in patterns, types, classes, instances, constructors, record labels and type variables. The methods in an instance keep their names, because the class defines them. If the solution defines the class too, its methods get placeholders. For example, `isLeap year = mod year 4 == 0` and `isLeapYear y = mod y 4 == 0`, each with its signature, used to get different representations, and now generate the same representation.
- **Line breaks and indentation no longer matter.** For example, `f = 1` on one line and `f =` with `1` indented on the next line now generate the same representation.
- **The Unicode symbols are the same as the ASCII ones**, because the compiler reads them the same. This covers `∷`, `→`, `←`, `⇒` and `∀`. For example, `f :: Int → Int` and `f :: Int -> Int` now generate the same representation.
- **Brackets around an operator expression still count**, because the grammar reads every chain of operators from the left, whatever the operators' fixity. Other brackets that only group no longer matter. For example, `f x = g ((h x))` and `f x = g (h x)` now generate the same representation, and `(a + b) * c` and `a + b * c` are still different.
- **A record pun is the same as the field written in full**, in a record and in a pattern. For example, `f x = { x }` and `f x = { x: x }` now generate the same representation.
- **Strings written in different ways are the same.** Rosetta reads the `\n`, `\r`, `\t`, `\\`, `\"` and `\'` escapes, and any other escape keeps its spelling. For example, `f = """you"""` and `f = "you"` now generate the same representation. A character keeps its quotes, so `'a'` and `"a"` are still different.
- **Numbers written in different ways are the same.** For example, `f = 0xFF` and `f = 255` now generate the same representation, and so do `1_000` and `1000`. `1` and `1.0` are still different, because PureScript reads `1` as an Int and `1.0` as a Number.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

PureScript's parser reads each of these pairs as the same program, so Rosetta gives them one representation.

- Unicode symbols: `∷` → `::`, `→` → `->`, `∀` → `forall`, `⇒` → `=>` and `←` → `<-`.
- Quote style: `"""you"""` → `"you"`.
- An escape and the character it stands for: `"a\"b"` → `"""a"b"""`.
- Number syntax: `1_000` → `1000`, `0xFF` → `255`, `1.50` → `1.5` and `1e3` → `1000.0`.
- Brackets that only group: `g ((h x))` → `g (h x)`, and `-(x)` → `-x`.
- A record pun: `{ x }` → `{ x: x }`.
