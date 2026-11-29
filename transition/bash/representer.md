# How Rosetta differs from the original Bash representer

Bash had no representer of its own, so it used Basic, the token-based representation.
These are the Bash-specific changes from Basic:

- **The names defined by the solution no longer matter.** These are functions and the commands that call them, and the variables that the solution assigns to, declares with `local`, `declare`, `export` or `readonly`, loops over, changes in arithmetic (`(( n++ ))`), assigns an item of (`seen[$w]=1`), or fills with `read`, `mapfile`, `readarray`, `printf -v` or `getopts`. Bash's own variables, such as `IFS`, `REPLY` and `BASH_REMATCH`, keep their names, and so do the positional and special parameters (`$1`, `$@`) and the commands not defined by the solution, such as `tr` or a `die` from a sourced `utils.bash`. For example, `while read -r line; do echo "$line"; done` and `while read -r row; do echo "$row"; done` used to get different representations, and now generate the same representation.
- **Line breaks and `;` no longer matter.** This covers the `;` between commands, a `;` or line break before `then` and `do`, and the `;;` that ends a `case` item. For example, `if a; then` and `if a` with `then` on the next line now generate the same representation.
- **The three ways to write a function are the same.** `function f { ... }`, `function f() { ... }` and `f() { ... }` generate the same representation. For example, `function f { echo 1; }` and `f() { echo 1; }` now generate the same representation.
- **Backquotes and `$(...)` are the same, and so are `$[...]` and `$((...))`.** For example, ``x=`date` `` and `x=$(date)` now generate the same representation.
- **The `(` before a `case` pattern no longer matters.** For example, `(a) b ;;` and `a) b ;;` now generate the same representation.
- **Single quotes, double quotes and `$'...'` are the same for a string with the same value.** For example, `echo 'a b'` and `echo "a b"` now generate the same representation. In double quotes, Rosetta reads the escapes `\"`, `\\`, `\$` and `` \` ``, and drops a `\` at the end of a line. In `$'...'`, it reads `\n`, `\t`, `\r`, `\\`, `\'` and `\"`, and keeps a string with any other escape as it is written. A double-quoted string that holds an expansion stays apart from the bare expansion, and an unquoted word stays apart from a quoted string, so `echo "$x"` and `echo $x` still get different representations.
- **Numbers inside arithmetic are written as their values**, as Bash reads them. For example, `$(( 010 ))` and `$(( 8 ))` now generate the same representation. Outside arithmetic, Bash reads a number as text, so it keeps its spelling, and `x=010` and `x=8` still get different representations.
- **Every `source` and `.` command counts as an import.** For example, `source ./utils.bash` followed by `echo 1`, and `echo 1` on its own, now generate the same representation.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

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
