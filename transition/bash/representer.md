Rosetta replaces Basic, the token-based representation that Bash used before, because Bash had no representer of its own.
[The README](../README.md#representer) lists the differences that apply to every language.

- The names of functions and variables chosen by the student make no difference.
- Line breaks, `;` and the `;;` before `esac` make no difference.
- The three ways to write a function, and backquotes and `$(...)`, share a representation.
- Numbers inside arithmetic are written as their values.

## Solutions that now share a representation

- The names defined by the solution make no difference. These are functions and the commands that call them, and the variables that the solution assigns to, declares with `local`, `declare`, `export` or `readonly`, loops over, changes in arithmetic (`(( n++ ))`), assigns an item of (`seen[$w]=1`), or fills with `read`, `mapfile`, `readarray`, `printf -v` or `getopts`. Bash's own variables, such as `IFS`, `REPLY` and `BASH_REMATCH`, keep their names, and so do the positional and special parameters (`$1`, `$@`) and the commands not defined by the solution, such as `tr` or a `die` from a sourced `utils.bash`.
  `while read -r line; do echo "$line"; done` and `while read -r row; do echo "$row"; done` were two representations. Now they're one.
- Line breaks and the `;` between commands make no difference, and nor do a `;` or line break before `then` and `do`, or the `;;` that ends a `case` item.
  `if a; then` and `if a` with `then` on the next line were two representations. Now they're one.
- `function f { ... }`, `function f() { ... }` and `f() { ... }` share a representation.
  `function f { echo 1; }` and `f() { echo 1; }` were two representations. Now they're one.
- Backquotes share a representation with `$(...)`, and `$[...]` with `$((...))`.
  ``x=`date` `` and `x=$(date)` were two representations. Now they're one.
- The `(` before a `case` pattern makes no difference.
  `(a) b ;;` and `a) b ;;` were two representations. Now they're one.
- Single quotes, double quotes and `$'...'` make no difference to a string with the same value. A double-quoted string that holds an expansion stays apart from the bare expansion, and an unquoted word stays apart from a quoted string.
  `echo 'a b'` and `echo "a b"` were two representations. Now they're one. `echo "$x"` and `echo $x` are still two.
- Inside arithmetic, each number is written as its value, as Bash reads it. Outside arithmetic, Bash reads a number as text, so it keeps its spelling.
  `$(( 010 ))` and `$(( 8 ))` were two representations. Now they're one. `x=010` and `x=8` are still two.
- Every `source` and `.` command counts as an import.
  `source ./utils.bash` followed by `echo 1`, and `echo 1` on its own, were two representations. Now they're one.

## Spellings that share a representation

Bash's parser reads each of these pairs as the same program, so Rosetta gives them one representation.

- The three ways to write a function: `function f { ... }` → `f() { ... }`, and `function f() { ... }` → `f() { ... }`.
- A `;` and a line break between commands: `a; b` → `a` and `b` on two lines.
- A `;` or a line break before `then` and `do`: `if a; then` → `if a` and `then` on two lines.
- A `;` after the header of a `for ((...))` loop: `for ((i = 0; i < 3; i++)); do` → `for ((i = 0; i < 3; i++)) do`.
- The `;;` before `esac`: `a) b ;;` and then `esac` → `a) b` and then `esac`.
- The `(` before a `case` pattern: `(a) b ;;` → `a) b ;;`.
- Backquotes and `$(...)`: `` `date` `` → `$(date)`.
- The old arithmetic spelling: `$[1 + 2]` → `$((1 + 2))`.
- Brackets that only group in arithmetic: `(( (a * b) + c ))` → `(( a * b + c ))`.
- Quote style: `'a b'` → `"a b"`, and `$'a\tb'` → the same string written with a real tab.
- An escape in double quotes and the character it stands for: `"\$x"` → `'$x'`, and a `\` at the end of a line inside double quotes → nothing.
- Number spelling in arithmetic: `0x1F` → `31`, `010` → `8` and `2#101` → `5`.
