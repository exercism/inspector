Rosetta replaces Basic for 8th. 8th had no representer of its own, so the track used Basic, which split the code at whitespace and kept every word, comments included.
[The README](../README.md#representer) lists the differences that apply to every language.

- Comments make no difference, including stack-effect comments such as `\ n -- ?`. Basic kept them.
- Line breaks and spacing make no difference.
- Rosetta renames every word the solution defines, and Basic renamed none.
- Strings and numbers are read as their values, so `0xff`, `$ff` and `255` are the same.
- `needs` lines make no difference.
- Every 8th solution will get a new representation.

## Solutions that now share a representation

- Rosetta drops every comment: `\ text`, `-- text`, `SED: text` and `(* text *)`. Basic had no way to find 8th's comments, so it kept them.
  `: f \ n -- n` followed by `2 n:* ;` and `: f 2 n:* ;` were two representations. Now they're one.
- Line breaks and the spaces between words make no difference. Basic kept the line breaks.
  `: f 2 n:* ;` on one line and the same definition over three lines were two representations. Now they're one.
- Rosetta renames every word defined with `:`, `constant` or `var`, wherever it appears, including after `'`.
  `: double 2 n:* ; ' double w:exec` and `: twice 2 n:* ; ' twice w:exec` were two representations. Now they're one, and `w:exec` keeps its name.
- Rosetta drops each `needs` line, as an import.
  `needs types/set` followed by `: f 1 ;` and `: f 1 ;` on its own were two representations. Now they're one.

## Other changes

- Every 8th solution will get a new representation, because 8th's version goes from Basic's 5 to 6.

## Spellings that share a representation

8th's reader reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic kept each of them as it was written.

- A definition that starts with `;:` and one that starts with `:` after a `;`: `: f 1 ;: g 2 ;` → `: f 1 ; : g 2 ;`.
- A comma between the items of an array or a map, and a space: `[1, 2]` → `[1 2]`.
- A bare key in a map and the same key as a string: `{ a: 1 }` → `{ "a": 1 }`.
- An escape in a string and the character it stands for: `"a\tb"` → a string with a tab, and `"a\nb"` → a string with a line break.
- Number spelling: `0xff` → `255`, `$ff` → `255`, `1.50` → `1.5` and `1e3` → `1000.0`. 8th keeps integers and decimals apart, so `1.0` and `1` stay apart. A number with a multiplier, such as `1k`, keeps its text.
