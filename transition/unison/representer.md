# How Rosetta differs from the original Unison representer

Unison had no representer of its own, so it used Basic, the token-based representation.
These are the Unison-specific changes from Basic:

- **The names defined by the solution no longer matter.** These are terms and their parameters, the parameters of lambdas, the variables in patterns, types with their constructors and record fields, abilities with their operations, and type variables. A namespace before a name keeps its text, such as the `leap.` of `leap.leap`. For example, `square x = x * x` and `sq n = n * n` used to get different representations, and now generate the same representation.
- **A name with a capital letter in a pattern keeps its name**, because Unison reads it as a constructor. A name in lower case in a pattern is a variable, and gets a placeholder. For example, `Less -> 1` and `Greater -> 1` in a `match` get different representations.
- **Documentation blocks, everything after a `---` line, `use` clauses and layout no longer matter.** Basic kept line breaks, the spaces between tokens and the indentation of each line. For example, `x = 1` followed by a `---` line and `test> check true`, and `x = 1` on its own, now generate the same representation.
- **Brackets around a single part, or around the whole of an expression, no longer matter.** For example, `f (x) y` and `f x y` now generate the same representation, and so do `x = (a + b)` and `x = a + b`. The grammar writes each expression as a flat list of its parts, and the brackets are the only sign of how the parts group, so other brackets stay. For example, `(a + b) * c` and `a + b * c` get different representations, and so do `a + (b * c)` and `a + b * c`. An operator in brackets also stays apart from the operator, so `foldLeft (+) 0 xs` and `foldLeft + 0 xs` get different representations.
- **Every number is written as its value.** For example, `x = 0x1f` and `x = 31` now generate the same representation, and so do `1.50` and `1.5`. `1` (a Nat), `+1` (an Int) and `1.0` (a Float) get different representations.
- **Every string is written as its value, with its `\n`, `\t`, `\\` and `\"` escapes read.** Any other escape keeps its text, and so do raw strings (`"""`) and characters. For example, `"a\tb"` and the same string written with a real tab now generate the same representation.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

One of the README's global changes only partly applies to Unison:

- **Brackets that only group inside an expression still make a difference**, as described above. For example, `(a + b) * c` and `a + b * c` get different representations.

## Syntactic sugar that generates the same representation

Unison's parser reads each of these pairs as the same program, so Rosetta gives them one representation.

- Number syntax: `0x1f` → `31`, `1.50` → `1.5`, `1e3` → `1000.0` and `-0` → `+0`.
- Brackets around a single part or a whole expression: `f (x) y` → `f x y`, `g ((h x))` → `g (h x)`, `x = (a + b)` → `x = a + b`, `| (x > 0) -> 1` → `| x > 0 -> 1`, `Some (x) -> x` → `Some x -> x` and `(Nat) -> Nat` → `Nat -> Nat`.
- An escape and the character it stands for: `"a\tb"` → the same string written with a real tab.
