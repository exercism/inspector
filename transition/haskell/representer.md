# How Rosetta differs from the original Haskell representer

Haskell had no representer of its own, so the track used Basic. These are the Haskell-specific changes from Basic:

- **Line breaks and indentation make no difference.** Basic kept each line and the width of its indentation. For example, `f x =` with `x` on the next line and `f x = x` used to get different representations, and now generate the same representation. Haskell's parser reads both as the same function.
- **Explicit braces and semicolons are the same as layout.** For example, `case x of { 0 -> 1; _ -> 2 }` and the same two cases on separate lines now generate the same representation. Haskell's parser reads layout as another way to write the braces and semicolons.
- **The Unicode symbols, such as `∷` and `→`, are the same as their ASCII spellings.** For example, `f ∷ Int → Int` and `f :: Int -> Int` now generate the same representation. GHC reads them as the same symbols.
- **A `package.yaml` submitted with the solution makes no difference**, because Rosetta reads only `.hs` files. For example, a solution with `package.yaml` and the same `src/Leap.hs` without it now generate the same representation.
- **The module's export list now makes a difference.** Basic dropped the export list from a `module` line written on one line. For example, `module Leap (isLeapYear) where` and `module Leap where` used to generate the same representation, and now get different ones. The export list decides which functions other modules can use, and a mentor might comment on a module that exports its helpers.
- **Number spellings with the same value, and a string's common escapes, make no difference.** The list below gives each one.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

GHC's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic did the same for a dot with no spaces, and gave every other pair two representations.

- Unicode symbols: `∷` → `::`, `→` → `->`, `←` → `<-`, `⇒` → `=>` and `∀` → `forall`.
- Braces and semicolons in place of layout: `do { x <- getLine; pure x }` → the two statements on separate lines, and the same for `case ... of { ... }`.
- Number syntax: `1_000` → `1000`, `0x1F` → `31`, `0o17` → `15`, `0b11` → `3`, `1.50` → `1.5` and `1e3` → `1000.0`. `1` and `1.0` stay apart, because Haskell reads `1.0` as a fraction.
- An escape and the character it stands for: `"a\tb"` → the string with a real tab. Rosetta reads `\n`, `\t`, `\\` and `\"`, and any other escape keeps its spelling, so `"\x41"` and `"A"` stay apart.
- Brackets that only group: `g ((h x))` → `g (h x)`, `a + (g x)` → `a + g x`, and `f x = (g x)` → `f x = g x`. Brackets around an operator expression inside another operator expression stay, as in `(a * b) + c`, because the grammar reads every chain of operators from the right.
- A dot with no spaces between two names: `not.isSpace` → `not . isSpace`, unless the module turns on `OverloadedRecordDot`.
