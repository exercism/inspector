# How Rosetta differs from the original Free Pascal representer

Free Pascal had no representer of its own, so the track used Basic, which splits the code into tokens, keeps line breaks and renames nothing.
[suggestions.md](./suggestions.md) lists further changes for the maintainers to discuss.

These are the Free Pascal-specific changes from Basic:

- **The case of keywords and library names no longer matters**, because Free Pascal ignores it. We write them all in lower case, and strings keep their case. For example, `Result := IntToStr(Year)` and `result := inttostr(year)` used to get different representations, and now generate the same representation.
- **`otherwise` and `else` in a `case` are the same.** For example, `case x of 1: a; otherwise b end` and `case x of 1: a; else b end` now generate the same representation. Free Pascal reads `otherwise` as another spelling of `else`.
- **A `;` before `end` no longer matters.** For example, `begin a; b; end` and `begin a; b end` now generate the same representation. Pascal reads the extra `;` as an empty statement.
- **A character code is the same as the character it stands for**, and so is `''` inside a string. For example, `S := 'it''s' + #65` and `S := 'it'#39's' + 'A'` now generate the same representation. A code above 127, such as `#200`, keeps its spelling, because its value depends on the string type. Free Pascal reads each pair as the same string.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

Free Pascal's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic kept each of them as written.

- The case of keywords and names: `BEGIN Result := X END` → `begin result := x end`.
- Quote style and character codes: `'it''s'` → `'it'#39's'`, `'a'#10'b'` → `'a'#$0A'b'`, and `#65` → `'A'`.
- Number syntax: `$FF` → `255`, `%11` → `3`, `&10` → `8` and `1.50` → `1.5`. An integer and a real stay apart, so `1` and `1.0` stay apart.
- A negative number and a minus sign before a number: `-1` → `- 1`.
- `otherwise` and `else` in a `case`: `case x of 1: a; otherwise b end` → `case x of 1: a; else b end`.
- Brackets that only group: `(a * b) + c` → `a * b + c`.
- A `;` before `end`: `begin a; b; end` → `begin a; b end`.
