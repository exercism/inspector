Rosetta replaces Basic for Free Pascal, because Free Pascal had no representer of its own. Basic splits the code into tokens, keeps line breaks and renames nothing.
[The README](../README.md#representer) lists the differences that apply to every language.
[suggestions.md](./suggestions.md) lists further changes for the maintainers to discuss.

- The case of keywords and library names makes no difference.
- `otherwise` and `else` in a `case` make no difference.
- A `;` before `end` makes no difference.
- A character code such as `#65` shares a representation with the character it stands for.

## Solutions that now share a representation

- Free Pascal ignores the case of names and keywords, so Rosetta writes them all in lower case. Strings keep their case.
  `Result := IntToStr(Year)` and `result := inttostr(year)` were two representations. Now they're one.
- `otherwise` and `else` in a `case` share a representation.
  `case x of 1: a; otherwise b end` and `case x of 1: a; else b end` were two representations. Now they're one.
- A `;` before `end` makes no difference.
  `begin a; b; end` and `begin a; b end` were two representations. Now they're one.
- A character code shares a representation with the character it stands for, and the same goes for `''` inside a string.
  `S := 'it''s' + #65` and `S := 'it'#39's' + 'A'` were two representations. Now they're one.

## Spellings that share a representation

Free Pascal's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic kept each of them as written.

- The case of keywords and names: `BEGIN Result := X END` → `begin result := x end`.
- Quote style and character codes: `'it''s'` → `'it'#39's'`, `'a'#10'b'` → `'a'#$0A'b'`, and `#65` → `'A'`.
- Number spelling: `$FF` → `255`, `%11` → `3`, `&10` → `8` and `1.50` → `1.5`. An integer and a real stay apart, so `1` and `1.0` stay apart.
- A negative number and a minus sign before a number: `-1` → `- 1`.
- `otherwise` and `else` in a `case`: `case x of 1: a; otherwise b end` → `case x of 1: a; else b end`.
- Brackets that only group: `(a * b) + c` → `a * b + c`.
- A `;` before `end`: `begin a; b; end` → `begin a; b end`.
