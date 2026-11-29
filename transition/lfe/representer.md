# How Rosetta differs from the original Lisp Flavoured Erlang representer

Lisp Flavoured Erlang had no representer of its own, so the track used Basic, which splits the code into tokens line by line and renames nothing.
These are the LFE-specific changes:

- **Line breaks and the spaces between forms no longer matter.** Basic kept each line. For example, `(defun f (x) (+ x 1))` on one line used to get a different representation from the same function with `(+ x 1)` on its own line, and now they generate the same representation. LFE's reader reads both as the same form.
- **Square and round brackets are the same**, because LFE's reader reads them the same way. For example, `(let [(x 1)] x)` and `(let ((x 1)) x)` used to get different representations, and now generate the same representation.
- **A quote mark is the same as the form it stands for.** For example, `'ok` and `(quote ok)` used to get different representations, and now generate the same representation. LFE's reader reads `'ok` as `(quote ok)`.
- **`include-lib` and `include-file` make no difference**, and nor do `import` and `module-alias` inside `defmodule`, as with other imports. `export` still counts. For example, `(include-lib "lfe/include/clj.lfe")` followed by `(defun f () 1)` now generates the same representation as `(defun f () 1)` on its own. A solution that passes its tests has already loaded what it needs.
- **An atom gets the same placeholder as a function with the same name**, because we rename by text. For example, in `(defun go () (spawn 'go))`, both `go`s get the same placeholder.
- **The functions made by a record keep their names.** For example, `make-robot` keeps its name, and the record and its fields get placeholders. LFE makes these names from the record's name, so the solution never writes them in a definition.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

LFE's reader reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic gave each pair two representations.

- Square brackets and round brackets: `(let [(x 1)] x)` → `(let ((x 1)) x)`.
- A quote mark and the form it stands for: `'ok` → `(quote ok)`, `'(1 2)` → `(quote (1 2))`, `` `(a ,b ,@c) `` → `(backquote (a (comma b) (comma-at c)))`, and `#'f/2` → `(function f 2)`.
- A symbol between bars and the same symbol without them: `|abc|` → `abc`.
- The two ways to write a binary of a string: `#"abc"` → `#B("abc")`.
- An escape in a string and the character it stands for: `"a\nb"` → the same string with a real line break. Rosetta reads `\n`, `\t`, `\\` and `\"`, and a string with any other escape keeps its spelling.
- The two ways to write a character: `#\x41;` → `#\A`.
- Number syntax: `#x1F` → `31`, `#16r1F` → `31`, `#b101` → `5`, `#o17` → `15` and `1.50` → `1.5`. `1` and `1.0` stay apart.
