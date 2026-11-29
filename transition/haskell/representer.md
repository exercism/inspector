Rosetta replaces Basic for Haskell, because Haskell had no representer of its own.
[The README](../README.md#representer) lists the differences that apply to every language.

- Line breaks and indentation make no difference, and nor do explicit braces and semicolons.
- The Unicode symbols, such as `∷` and `→`, give the same representation as their ASCII spellings.
- A `package.yaml` submitted with the solution makes no difference.
- The module's export list now makes a difference.
- Number spellings with the same value, and a string's common escapes, make no difference.

## Solutions that now share a representation

- Line breaks and indentation make no difference. Basic kept each line and the width of its indentation.
  `f x =` with `x` on the next line and `f x = x` were two representations. Now they're one.
- Explicit braces and semicolons share a representation with layout.
  `case x of { 0 -> 1; _ -> 2 }` and the same two cases on separate lines were two representations. Now they're one.
- The Unicode symbols share a representation with their ASCII spellings.
  `f ∷ Int → Int` and `f :: Int -> Int` were two representations. Now they're one.
- A `package.yaml` submitted with the solution makes no difference, because Rosetta reads only `.hs` files.
  A solution with `package.yaml` and the same `src/Leap.hs` without it were two representations. Now they're one.

## Solutions that no longer share a representation

- The module's export list makes a difference. Basic dropped the export list from a `module` line written on one line.
  `module Leap (isLeapYear) where` and `module Leap where` were one representation. Now they're two.

## Spellings that share a representation

GHC's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic did the same for a dot with no spaces, and gave every other pair two representations.

- Unicode symbols: `∷` → `::`, `→` → `->`, `←` → `<-`, `⇒` → `=>` and `∀` → `forall`.
- Braces and semicolons in place of layout: `do { x <- getLine; pure x }` → the two statements on separate lines, and the same for `case ... of { ... }`.
- Number spelling: `1_000` → `1000`, `0x1F` → `31`, `0o17` → `15`, `0b11` → `3`, `1.50` → `1.5` and `1e3` → `1000.0`. `1` and `1.0` stay apart, because Haskell reads `1.0` as a fraction.
- An escape and the character it stands for: `"a\tb"` → the string with a real tab. Rosetta reads `\n`, `\t`, `\\` and `\"`, and any other escape keeps its spelling, so `"\x41"` and `"A"` stay apart.
- Brackets that only group: `g ((h x))` → `g (h x)`, `a + (g x)` → `a + g x`, and `f x = (g x)` → `f x = g x`. Brackets around an operator expression inside another operator expression stay, as in `(a * b) + c`, because the grammar reads every chain of operators from the right.
- A dot with no spaces between two names: `not.isSpace` → `not . isSpace`, unless the module turns on `OverloadedRecordDot`.
