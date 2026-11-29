Rosetta replaces Basic, the token-based representation that Prolog used before, because Prolog had no representer of its own.
[The README](../README.md#representer) lists the differences that apply to every language.

- The names of predicates and variables chosen by the student make no difference.
- Line breaks and brackets around goals make no difference.
- `'ok'` and `ok`, `[a|[b, c]]` and `[a, b, c]`, and `0'a` and `97` share a representation.
- The module declaration counts, so two solutions that export different predicates are now apart.
- `-1` and `- 1` are now apart.

## Solutions that now share a representation

- The names defined by the solution make no difference. Every predicate defined by a fact, a rule or a grammar rule gets a placeholder wherever its name appears, and so does every variable. `_` keeps its name, because each `_` is a different variable.
  `leap(Year) :- 0 is Year mod 4.` and `is_leap(Y) :- 0 is Y mod 4.` were two representations. Now they're one.
- Line breaks and brackets that only group make no difference.
  `f(X) :- g(X),` with `h(X).` on the next line, and `f(X) :- g(X), h(X).` on one line, were two representations. Now they're one.
  `f(X) :- (X > 1 -> true ; false).` and `f(X) :- X > 1 -> true ; false.` were two representations. Now they're one.
- A quoted atom that doesn't need its quotes shares a representation with the bare atom, and the spacing inside an empty list or braces makes no difference.
  `X = 'ok'` and `X = ok` were two representations. Now they're one, and so are `X = [ ]` and `X = []`.
- Each double-quoted string is written as its value, with its `\n`, `\t`, `\\`, `\"`, `\'` and `` \` `` escapes read, and a quote written twice read as one quote. Any other escape keeps its spelling.
  `X = "say ""hi"""` and `X = "say \"hi\""` were two representations. Now they're one.
- A list with a list as its tail shares a representation with the one list.
  `X = [a|[b, c]]` and `X = [a, b, c]` were two representations. Now they're one, and so are `[a|[]]` and `[a]`.
- Each number is written as its value, including a character code. `1` and `1.0` stay apart, because Prolog reads `1.0` as a float.
  `X = 1_000` and `X = 1000` were two representations. Now they're one, and so are `0x1F` and `31`, and `0'a` and `97`.

## Solutions that no longer share a representation

- The module declaration counts, because it isn't an import. Basic dropped `:- module(...)`. `:- use_module(...)` and `:- ensure_loaded(...)` make no difference, as before.
  `:- module(leap, [leap/1]).` and `:- module(leap, [leap/1, other/0]).` above the same code were one representation. Now they're two.
- `-1` is a number and `- 1` is the term `-(1)`, so they are now apart.
  `X = -1` and `X = - 1` were one representation. Now they're two.

## Spellings that share a representation

Prolog's reader reads each of these pairs as the same term, so Rosetta gives them one representation.

- Quote style: `'ok'` → `ok`.
- An escape and the character it stands for: `"a\tb"` → a string with a tab, and `"say ""hi"""` → `"say \"hi\""`.
- A list with a list as its tail: `[a|[b, c]]` → `[a, b, c]`, and `[a|[]]` → `[a]`.
- The spacing inside an empty list or braces: `[ ]` → `[]`, and `{ }` → `{}`.
- Number spelling: `1_000` → `1000`, `0x1F` → `31`, `0b11` → `3`, `0o7` → `7`, `1.0e3` → `1000.0`, `0'a` → `97` and `0' ` → `32`.
- Brackets that only group: `(X > 1 -> true ; false)` → `X > 1 -> true ; false`, and `-(1)` → `- 1`.
