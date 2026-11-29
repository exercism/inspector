# How Rosetta differs from the original Idris representer

Idris had no representer of its own, so the track used Basic. These are the Idris-specific changes from Basic:

- **Line breaks and indentation make no difference.** Basic kept each line and the width of its indentation. For example, `f x =` with `x` on the next line and `f x = x` used to get different representations, and now generate the same representation. Idris's parser reads both as the same function.
- **Explicit braces and semicolons are the same as layout.** For example, `case x of { Z => 0; _ => 1 }` and the same two cases on separate lines now generate the same representation. Idris's parser reads layout as another way to write the braces and semicolons.
- **An implementation with and without the `implementation` keyword is the same.** For example, `Show A where` and `implementation Show A where`, with the same `show`, now generate the same representation. Idris reads the keyword as optional.
- **The Unicode arrows `←` and `⇒` are the same as `<-` and `=>`.** Idris reads them as the same symbols.
- **A lower case name in a type is a type variable**, so it gets a placeholder like any name the solution defines, unless it is applied to arguments. For example, `f : a -> a` with `f x = x` and `f : b -> b` with `f y = y` now generate the same representation. Idris binds such a name in the definition itself, so the name a student picks makes no difference.
- **If a solution implements a library interface, such as `Show`, the names of its methods, such as `show`, get placeholders everywhere**, including in calls on other types. For example, in `Show A where show _ = "a"` and `f n = show n`, both `show`s get the same placeholder. Rosetta renames every name the solution defines, wherever it appears, and the solution defines `show` for its own type.
- **Number spellings with the same value, and a string's common escapes, make no difference.** The list below gives each one.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

Idris's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic did the same for `\ case` and `\case`, and gave every other pair two representations.

- Unicode arrows: `←` → `<-`, and `⇒` → `=>`.
- Braces and semicolons in place of layout: `case x of { Z => 0; _ => 1 }` → the two cases on separate lines.
- Number syntax: `1_000` → `1000`, `0x1F` → `31`, `1.50` → `1.5` and `1.0e3` → `1000.0`. `1` and `1.0` stay apart, because Idris reads `1.0` as a `Double`.
- An escape and the character it stands for: `"a\tb"` → the string with a real tab. Rosetta reads `\n`, `\t`, `\\` and `\"`, and any other escape keeps its spelling. A character keeps its quotes, so `'a'` and `"a"` stay apart.
- Brackets that only group, when they sit outside any operator expression: `f x = (g x)` → `f x = g x`, `if (a == b) then ...` → `if a == b then ...`, and `[(f 1), 2]` → `[f 1, 2]`. Brackets in the middle of an expression stay, as in `(a - b) - c`, because the grammar doesn't know the operators' precedence.
- The `implementation` keyword: `Show A where` → `implementation Show A where`.
- A space in `\case`: `\ case` → `\case`.
