# How Rosetta differs from the original SQLite representer

SQLite had no representer of its own, so the track used Basic. These are the SQLite-specific changes from Basic:

- **Rosetta renames every kind of name the solution defines.** Basic renamed none. Rosetta renames the tables, views, triggers and indexes created by the solution, the columns of its tables, its common table expressions and their columns, and the aliases of columns and tables. For example, `CREATE TABLE totals (n INTEGER);` and `CREATE TABLE sums (m INTEGER);` used to get different representations, and now generate the same representation. The tables and columns of the exercise's schema keep their names.
- **The case of keywords and names makes no difference**, because SQLite reads them in any case. For example, `SELECT Upper(name) FROM people;` and `select upper(NAME) from PEOPLE;` now generate the same representation. A double-quoted name keeps its case.
- **A double-quoted text stays apart from both a name and a string.** SQLite reads a double-quoted text as a name if a column has that name, and as a string otherwise, so Rosetta can't tell which it is. For example, `SELECT "name" FROM people;` and `SELECT name FROM people;` stay apart, and so do `SELECT "it's";` and `SELECT 'it''s';`.
- **`AS` before an alias, `INNER` and `OUTER` in a join, and syntactic sugar for equals and not equals make no difference.** For example, `SELECT name AS n FROM people;` and `SELECT name n FROM people;` now generate the same representation, and so do `a INNER JOIN b` and `a JOIN b`, and `1 == 1` and `1 = 1`.
- **A `;` after the last statement makes no difference.** For example, `SELECT 1;` and `SELECT 1` now generate the same representation.
- **Every SQLite solution will get a new representation**, because SQLite's version goes from Basic's 5 to 6.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

SQLite's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic kept each of them as it was written.

- The case of keywords and names: `SELECT Upper(A)` → `select upper(a)`.
- Backticks around a name: `` `total` `` → `total`.
- Quote style inside a string: `'it''s'` → the value `it's`.
- Number syntax: `0x1F` → `31`, `1e3` → `1000.0`, `.50` → `0.5` and `007` → `7`.
- Brackets that only group: `(a * b) + c` → `a * b + c`.
- A `;` after the last statement: `SELECT 1;` → `SELECT 1`.
- `AS` before an alias: `SELECT a AS b` → `SELECT a b`.
- Syntactic sugar for equals and not equals: `a == b` → `a = b`, and `a <> b` → `a != b`.
- `RECURSIVE` after `WITH`: `WITH RECURSIVE a AS (...)` → `WITH a AS (...)`.
- `INNER` and `OUTER` in a join: `INNER JOIN` → `JOIN`, and `LEFT OUTER JOIN` → `LEFT JOIN`.
- `TEMPORARY` and `TEMP`: `CREATE TEMPORARY TABLE` → `CREATE TEMP TABLE`.
