Rosetta replaces Basic for Fortran, because Fortran had no representer of its own. Basic splits the code into tokens, keeps line breaks and renames nothing.
[The README](../README.md#representer) lists the differences that apply to every language.
[suggestions.md](./suggestions.md) lists further changes for the maintainers to discuss.

- The case of keywords and library names makes no difference.
- Line breaks and `&` continuations make no difference.
- The name after `end` and the spelling of an end statement make no difference.
- `.eq.` and `==`, and the other pairs of relational operators, make no difference.
- `(/ 1, 2 /)` and `[1, 2]` make no difference.

## Solutions that now share a representation

- Fortran ignores the case of names and keywords, so Rosetta writes them all in lower case. Strings keep their case.
  `MOD(year, 4) == 0 .AND. x` and `mod(year, 4) == 0 .and. x` were two representations. Now they're one.
- Line breaks make no difference, so a statement split with `&` shares a representation with the same statement on one line.
  `r = a .and. &` with `b` on the next line, and `r = a .and. b`, were two representations. Now they're one.
- The name after `end` and the kind of unit it ends make no difference.
  `end function is_leap_year`, `end function` and `end` were three representations. Now they're one.
- Fortran's parser reads `.eq.` and `==` as the same operator, and the same goes for `.ne.`, `.lt.`, `.le.`, `.gt.` and `.ge.`.
  `mod(year, 400) .EQ. 0` and `mod(year, 400) == 0` were two representations. Now they're one.
- An array written with `(/ /)` shares a representation with the same array written with `[ ]`.
  `x = (/ 1, 2 /)` and `x = [1, 2]` were two representations. Now they're one.
- A keyword with or without its space makes no difference.
  `else if (x < 0) then` and `elseif (x < 0) then` were two representations. Now they're one.

## Spellings that share a representation

Fortran's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic kept each of them as written.

- The case of keywords and names: `IF (A > B) THEN` → `if (a > b) then`, and `MOD(Year, 4)` → `mod(year, 4)`.
- Quote style: `'it''s'` → `"it's"`, and `"say ""hi"""` → `'say "hi"'`.
- Number spelling: `007` → `7`, `1e3` → `1000.0` and `1.5D0` → `1.50d0`. An integer, a default real and a double precision real stay apart, and a kind such as the `dp` in `2.0_dp` stays.
- Relational operators: `a .eq. b` → `a == b`, and the same for `.ne.`, `.lt.`, `.le.`, `.gt.` and `.ge.`.
- Array brackets: `(/ 1, 2 /)` → `[1, 2]`.
- A keyword with or without its space: `else if` → `elseif`, `go to` → `goto`, `double precision` → `doubleprecision`, and `intent(in out)` → `intent(inout)`.
- End statements: `end function f` → `end function` → `end`, and `end if` → `endif`.
- Brackets that only group: `(a * b) / c` → `a * b / c`.
- The `::` of a declaration: `integer :: f` → `integer f`.
- A `;` after a statement, and a `&` line continuation: `r = a > b;` → `r = a > b`.
