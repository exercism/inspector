Rosetta replaces Basic, the token-based representation that ABAP used before, because ABAP had no representer of its own.
[The README](../README.md#representer) lists the differences that apply to every language.

- The names chosen by the student make no difference.
- The case of keywords and names makes no difference.
- Line breaks and indentation make no difference.
- Chained statements, comparison keywords and `EXPORTING` share a representation with their shorter spellings.

## Solutions that now share a representation

- The names defined by the solution make no difference. These are classes, interfaces, methods, events, forms, parameters, types, structure components, variables, constants, field symbols, inline declarations such as `DATA(x)`, and the names given by `FOR`, `INDEX INTO`, `INIT`, `LET` and group keys.
  `DATA(total) = year + 1.` and `DATA(sum) = year + 1.` were two representations. Now they're one.
- ABAP ignores the case of names and keywords, so the case makes no difference. Strings keep their case.
  `IF year MOD 4 = 0.` and `if YEAR mod 4 = 0.` were two representations. Now they're one.
- Line breaks and indentation make no difference.
  `IF year MOD 4 = 0. result = abap_true. ENDIF.` on one line and the same statements on three lines were two representations. Now they're one.
- A chained statement shares a representation with its separate statements.
  `DATA: a TYPE i, b TYPE i.` and `DATA a TYPE i. DATA b TYPE i.` were two representations. Now they're one.
- `EQ`, `NE`, `LT`, `GT`, `LE` and `GE` share a representation with `=`, `<>`, `<`, `>`, `<=` and `>=`.
  `xsdbool( year MOD 4 EQ 0 )` and `xsdbool( year MOD 4 = 0 )` were two representations. Now they're one.
- `EXPORTING` in a method call with only exported parameters makes no difference.
  `check( EXPORTING year = year )` and `check( year = year )` were two representations. Now they're one.
- The `!` before a parameter's name makes no difference.
  `IMPORTING !year TYPE i` and `IMPORTING year TYPE i` were two representations. Now they're one.
- An escape in a string template shares a representation with the character it stands for.
  `|a\nb|` and the same template with a real line break were two representations. Now they're one.

## Spellings that share a representation

ABAP's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
A text literal such as `'abc'` and a string literal such as `` `abc` `` stay apart, because ABAP gives them different types, and a text literal keeps its trailing spaces.

- Keyword case: `IF x = 1.` → `if x = 1.`
- The case of a built-in name: `REVERSE( x )` → `reverse( x )`.
- Comparison keywords and their symbols, in any case: `a EQ b` → `a = b`, `a eq b` → `a = b`, `a NE b` → `a <> b`, `a LT b` → `a < b`, `a GT b` → `a > b`, `a LE b` → `a <= b` and `a GE b` → `a >= b`.
- A chained statement and its separate statements: `DATA: a TYPE i, b TYPE i.` → `DATA a TYPE i. DATA b TYPE i.`
- The `!` before a parameter's name: `IMPORTING !year TYPE i` → `IMPORTING year TYPE i`.
- `EXPORTING` in a method call: `f( EXPORTING a = 1 )` → `f( a = 1 )`.
- An escape in a string template and the character it stands for: `|a\nb|` → the template with a real line break.
- Brackets that only group: `x = ( x + 1 ).` → `x = x + 1.`
- Number spelling: `007` → `7`.
