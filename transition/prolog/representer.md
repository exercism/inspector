# How Rosetta differs from the original Prolog representer

Prolog had no representer of its own, so it used Basic, which splits the code into tokens and renames nothing.
These are the Prolog-specific changes:

- **The names chosen by the student no longer matter.** Every predicate defined by a fact, a rule or a grammar rule gets a placeholder wherever its name appears, and so does every variable. `_` keeps its name, because each `_` is a different variable. For example, `leap(Year) :- 0 is Year mod 4.` and `is_leap(Y) :- 0 is Y mod 4.` used to get different representations, and now generate the same representation.
- **Line breaks and brackets around goals no longer matter.** For example, `f(X) :- g(X),` with `h(X).` on the next line now generates the same representation as `f(X) :- g(X), h(X).` on one line, and `f(X) :- (X > 1 -> true ; false).` generates the same representation as `f(X) :- X > 1 -> true ; false.`.
- **Quotes that an atom doesn't need no longer matter**, and nor do spaces inside an empty list or braces. For example, `X = 'ok'` and `X = ok` now generate the same representation, and so do `X = [ ]` and `X = []`.
- **Strings written in different ways are the same.** Rosetta reads the `\n`, `\t`, `\\`, `\"`, `\'` and `` \` `` escapes, and a quote written twice as one quote. Any other escape keeps its spelling. For example, `X = "say ""hi"""` and `X = "say \"hi\""` now generate the same representation.
- **A list with a list as its tail is the same as the one list.** For example, `X = [a|[b, c]]` and `X = [a, b, c]` now generate the same representation, and so do `[a|[]]` and `[a]`.
- **Numbers written in different ways are the same**, including character codes. For example, `X = 1_000` and `X = 1000` now generate the same representation, and so do `0x1F` and `31`, and `0'a` and `97`. `1` and `1.0` are still different, because Prolog reads `1.0` as a float.
- **The module declaration now counts**, because it isn't an import. Basic dropped `:- module(...)`. For example, `:- module(leap, [leap/1]).` and `:- module(leap, [leap/1, other/0]).` above the same code used to generate the same representation, and now don't. The second one also makes `other/0` callable from outside the module, so the two modules do something different. `:- use_module(...)` and `:- ensure_loaded(...)` still make no difference.
- **`-1` and `- 1` are now different**, because `-1` is a number and `- 1` is the term `-(1)`. Basic gave them one representation.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

Prolog's reader reads each of these pairs as the same term, so Rosetta gives them one representation.

- Quote style: `'ok'` → `ok`.
- An escape and the character it stands for: `"a\tb"` → a string with a tab, and `"say ""hi"""` → `"say \"hi\""`.
- A list with a list as its tail: `[a|[b, c]]` → `[a, b, c]`, and `[a|[]]` → `[a]`.
- The spacing inside an empty list or braces: `[ ]` → `[]`, and `{ }` → `{}`.
- Number syntax: `1_000` → `1000`, `0x1F` → `31`, `0b11` → `3`, `0o7` → `7`, `1.0e3` → `1000.0`, `0'a` → `97` and `0' ` → `32`.
- Brackets that only group: `(X > 1 -> true ; false)` → `X > 1 -> true ; false`, and `-(1)` → `- 1`.
