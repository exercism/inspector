# How Rosetta differs from the original 8th representer

8th had no representer of its own, so the track used Basic. Basic split the code at whitespace and kept every word, comments included. These are the 8th-specific changes from Basic:

- **Comments make no difference, including stack-effect comments such as `\ n -- ?`.** Rosetta drops every comment: `\ text`, `-- text`, `SED: text` and `(* text *)`. Basic had no way to find 8th's comments, so it kept them. For example, `: f \ n -- n` followed by `2 n:* ;` and `: f 2 n:* ;` used to get different representations, and now generate the same representation.
- **Line breaks and the spaces between words make no difference.** Basic kept the line breaks. For example, `: f 2 n:* ;` on one line and the same definition over three lines now generate the same representation.
- **Rosetta renames every word the solution defines.** Basic renamed none. Rosetta renames every word defined with `:`, `constant` or `var`, wherever it appears, including after `'`. For example, `: double 2 n:* ; ' double w:exec` and `: twice 2 n:* ; ' twice w:exec` now generate the same representation, and `w:exec` keeps its name.
- **`needs` lines make no difference.** Rosetta drops each `needs` line, as an import. For example, `needs types/set` followed by `: f 1 ;` and `: f 1 ;` on its own now generate the same representation.
- **Every 8th solution will get a new representation**, because 8th's version goes from Basic's 5 to 6.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

8th's reader reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic kept each of them as it was written.

- A definition that starts with `;:` and one that starts with `:` after a `;`: `: f 1 ;: g 2 ;` → `: f 1 ; : g 2 ;`.
- A comma between the items of an array or a map, and a space: `[1, 2]` → `[1 2]`.
- A bare key in a map and the same key as a string: `{ a: 1 }` → `{ "a": 1 }`.
- An escape in a string and the character it stands for: `"a\tb"` → a string with a tab, and `"a\nb"` → a string with a line break.
- Number syntax: `0xff` → `255`, `$ff` → `255`, `1.50` → `1.5` and `1e3` → `1000.0`. 8th keeps integers and decimals apart, so `1.0` and `1` stay apart. A number with a multiplier, such as `1k`, keeps its text.
