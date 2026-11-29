# How Rosetta differs from the original ABAP representer

ABAP had no representer of its own, so it used Basic, the token-based representation.
These are the ABAP-specific changes from Basic:

- **The names defined by the solution no longer matter.** These are classes, interfaces, methods, events, forms, parameters, types, structure components, variables, constants, field symbols, inline declarations such as `DATA(x)`, and the names given by `FOR`, `INDEX INTO`, `INIT`, `LET` and group keys. For example, `DATA(total) = year + 1.` and `DATA(sum) = year + 1.` used to get different representations, and now generate the same representation.
- **The case of names and keywords no longer matters.** ABAP ignores it, so Rosetta does too. Strings keep their case. For example, `IF year MOD 4 = 0.` and `if YEAR mod 4 = 0.` now generate the same representation.
- **Line breaks and indentation no longer matter.** For example, `IF year MOD 4 = 0. result = abap_true. ENDIF.` on one line and the same statements on three lines now generate the same representation.
- **A chained statement and its separate statements are the same.** For example, `DATA: a TYPE i, b TYPE i.` and `DATA a TYPE i. DATA b TYPE i.` now generate the same representation. ABAP runs a chain the same as the separate statements.
- **The comparison keywords and their symbols are the same.** `EQ`, `NE`, `LT`, `GT`, `LE` and `GE` generate the same representation as `=`, `<>`, `<`, `>`, `<=` and `>=`. For example, `xsdbool( year MOD 4 EQ 0 )` and `xsdbool( year MOD 4 = 0 )` now generate the same representation. Each keyword is syntactic sugar for the same comparison.
- **`EXPORTING` no longer matters in a method call with only exported parameters.** For example, `check( EXPORTING year = year )` and `check( year = year )` now generate the same representation. ABAP passes the parameters the same way with or without it.
- **The `!` before a parameter's name no longer matters.** For example, `IMPORTING !year TYPE i` and `IMPORTING year TYPE i` now generate the same representation. The `!` only lets a parameter's name be a keyword.
- **An escape in a string template and the character it stands for are the same.** For example, `|a\nb|` and the same template with a real line break now generate the same representation. ABAP reads both as the same string.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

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
- Number syntax: `007` → `7`.
