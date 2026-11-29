# How Rosetta differs from the original COBOL representer

COBOL had no representer of its own, so it used Basic, the token-based representation.
These are the COBOL-specific changes from Basic:

- **The case of names, keywords and pictures no longer matters.** COBOL ignores it, so Rosetta does too. Strings keep their case. For example, `Move Ws-A To Ws-B.` and `MOVE WS-A TO WS-B.` used to get different representations, and now generate the same representation.
- **Line breaks, indentation and fixed-format columns no longer matter.** In fixed format, Rosetta ignores the sequence area in the first six columns, comment lines with `*` or `/` in the seventh column, and the columns after the 72nd on a line with a sequence number, as the compiler does. For example, a program with sequence numbers such as `000100` in its first six columns and the same program without them now generate the same representation.
- **The comment entries after `PROGRAM-ID` no longer matter.** These are `AUTHOR`, `INSTALLATION`, `DATE-WRITTEN`, `DATE-COMPILED` and `SECURITY`, which COBOL reads as comments. For example, a program with `AUTHOR. Ada.` and the same program without it now generate the same representation.
- **Each keyword has one spelling, and `IS`, `ARE` and `THEN` no longer matter**, because they never change a statement. Every other word stays, such as the `LENGTH OF` in `MOVE LENGTH OF X TO Y` or the `TRUE` in `SET X TO TRUE`. For example, `IF WS-A IS GREATER THAN WS-B` and `IF WS-A > WS-B` now generate the same representation.
- **A comma or semicolon between words no longer matters.** For example, `MOVE 0 TO WS-A, WS-B.` and `MOVE 0 TO WS-A WS-B.` now generate the same representation. COBOL reads a comma or semicolon as a space.
- **Full stops outside the PROCEDURE DIVISION's sentences no longer matter.** For example, `01 WS-A PIC 9(4).` and `01 WS-A PIC 9(4)` now generate the same representation. The full stop that ends a sentence in the PROCEDURE DIVISION stays, because it ends every open `IF`.
- **A picture is written with the count of each run of a symbol.** For example, `01 WS-A PIC 9999.` and `1 WS-A PIC 9(4).` now generate the same representation. COBOL reads both as the same picture.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style and number syntax.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

One of the README's global changes doesn't apply to COBOL:

- **Brackets in arithmetic and conditions still make a difference.** The grammar reads `AND` and `OR` with the same precedence, so the brackets are the only way to tell `(A OR B) AND C` from `A OR B AND C`. For example, `COMPUTE WS-A = (WS-A * 2) + 1.` and `COMPUTE WS-A = WS-A * 2 + 1.` get different representations, as they did before.

## Syntactic sugar that generates the same representation

COBOL's parser reads each of these pairs as the same program, so Rosetta gives them one representation.

- The case of keywords, names and pictures: `move Ws-X to ws-y` → `MOVE WS-X TO WS-Y`, and `PIC x(3)` → `PIC X(3)`.
- Quote style: `'it''s'` → `"it's"`.
- Number syntax: `007` → `7`, `+5` → `5`, `1.50` → `1.5`, and the level number `01` → `1`.
- Picture spelling: `PIC 9999` → `PIC 9(4)`, and `PIC X(2)X` → `PIC X(3)`.
- Comparisons: `IS GREATER THAN` → `>`, `NOT LESS THAN` → `>=`, `EQUAL`, `EQUALS` and `IS EQUAL TO` → `=`, and `NOT EQUAL TO` and `NOT =` → `<>`.
- Synonyms: `THROUGH` → `THRU`, `PICTURE` → `PIC`, `ZEROS` and `ZEROES` → `ZERO`, `SPACES` → `SPACE`, `HIGH-VALUES` → `HIGH-VALUE`, `LOW-VALUES` → `LOW-VALUE` and `QUOTES` → `QUOTE`, and `COMPUTE X EQUAL 1` → `COMPUTE X = 1`.
- Optional words: `IF X IS NUMERIC THEN` → `IF X NUMERIC`, `USAGE IS COMP` → `COMP`, and `IDENTIFICATION DIVISION. PROGRAM-ID. P.` → `PROGRAM-ID. P.`, which GnuCOBOL reads the same.
- Separators: a comma or semicolon between words is a space, so `MOVE 0 TO A, B` → `MOVE 0 TO A B`.
- Fixed-format columns: the sequence area, comment lines, and the columns after the 72nd on a line with a sequence number.
- The comment entries after `PROGRAM-ID`: `AUTHOR. Ada.` → nothing.
- Full stops outside the PROCEDURE DIVISION's sentences: `01 X PIC 9.` → `01 X PIC 9`.
