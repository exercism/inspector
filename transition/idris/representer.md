Rosetta replaces Basic for Idris, because Idris had no representer of its own.
[The README](../README.md#representer) lists the differences that apply to every language.

- Line breaks and indentation make no difference, and nor do explicit braces and semicolons.
- `Show A where` and `implementation Show A where` share a representation.
- The Unicode arrows `←` and `⇒` give the same representation as `<-` and `=>`.
- Number spellings with the same value, and a string's common escapes, make no difference.
- If a solution implements a library interface, the names of its methods, such as `show`, get placeholders everywhere.

## Solutions that now share a representation

- Line breaks and indentation make no difference. Basic kept each line and the width of its indentation.
  `f x =` with `x` on the next line and `f x = x` were two representations. Now they're one.
- Explicit braces and semicolons share a representation with layout.
  `case x of { Z => 0; _ => 1 }` and the same two cases on separate lines were two representations. Now they're one.
- An implementation with and without the `implementation` keyword shares a representation.
  `Show A where` and `implementation Show A where`, with the same `show`, were two representations. Now they're one.
- A lower case name in a type is a type variable, so it gets a placeholder like any name the solution defines, unless it is applied to arguments.
  `f : a -> a` with `f x = x` and `f : b -> b` with `f y = y` were two representations. Now they're one.

## Other changes

- If a solution implements an interface from the library, such as `Show`, the names of the methods it defines, such as `show`, get placeholders everywhere, including in calls on other types.
  In `Show A where show _ = "a"` and `f n = show n`, both `show`s get the same placeholder.

## Spellings that share a representation

Idris's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic did the same for `\ case` and `\case`, and gave every other pair two representations.

- Unicode arrows: `←` → `<-`, and `⇒` → `=>`.
- Braces and semicolons in place of layout: `case x of { Z => 0; _ => 1 }` → the two cases on separate lines.
- Number spelling: `1_000` → `1000`, `0x1F` → `31`, `1.50` → `1.5` and `1.0e3` → `1000.0`. `1` and `1.0` stay apart, because Idris reads `1.0` as a `Double`.
- An escape and the character it stands for: `"a\tb"` → the string with a real tab. Rosetta reads `\n`, `\t`, `\\` and `\"`, and any other escape keeps its spelling. A character keeps its quotes, so `'a'` and `"a"` stay apart.
- Brackets that only group, when they sit outside any operator expression: `f x = (g x)` → `f x = g x`, `if (a == b) then ...` → `if a == b then ...`, and `[(f 1), 2]` → `[f 1, 2]`. Brackets in the middle of an expression stay, as in `(a - b) - c`, because the grammar doesn't know the operators' precedence.
- The `implementation` keyword: `Show A where` → `implementation Show A where`.
- A space in `\case`: `\ case` → `\case`.
