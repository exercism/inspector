Rosetta replaces Basic for LFE, because LFE had no representer of its own.
[The README](../README.md#representer) lists the differences that apply to every language.

- Line breaks and the spaces between forms make no difference.
- Square brackets and round brackets share a representation.
- `'ok` and `(quote ok)` share a representation, and so do the other quote marks and their forms.
- `include-lib`, `include-file`, and `import` and `module-alias` inside `defmodule`, make no difference.
- An atom such as `'go` gets the same placeholder as a function called `go`.

## Solutions that now share a representation

- Line breaks and the spaces between forms make no difference. Basic kept each line.
  `(defun f (x) (+ x 1))` on one line and the same function with `(+ x 1)` on its own line were two representations. Now they're one.
- Square brackets and round brackets share a representation, because LFE's reader reads them the same way.
  `(let [(x 1)] x)` and `(let ((x 1)) x)` were two representations. Now they're one.
- A quote mark shares a representation with the form it stands for.
  `'ok` and `(quote ok)` were two representations. Now they're one.
- `include-lib` and `include-file` make no difference, and nor do `import` and `module-alias` inside `defmodule`, as other imports don't. `export` still counts.
  `(include-lib "lfe/include/clj.lfe")` followed by `(defun f () 1)` and `(defun f () 1)` on its own were two representations. Now they're one.

## Other changes

- Rosetta renames by text, so an atom gets the same placeholder as a function with the same name.
  In `(defun go () (spawn 'go))`, both `go`s get the same placeholder.
- The functions made by a record, such as `make-robot`, keep their names, and the record and its fields get placeholders.

## Spellings that share a representation

LFE's reader reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic gave each pair two representations.

- Square brackets and round brackets: `(let [(x 1)] x)` → `(let ((x 1)) x)`.
- A quote mark and the form it stands for: `'ok` → `(quote ok)`, `'(1 2)` → `(quote (1 2))`, `` `(a ,b ,@c) `` → `(backquote (a (comma b) (comma-at c)))`, and `#'f/2` → `(function f 2)`.
- A symbol between bars and the same symbol without them: `|abc|` → `abc`.
- The two ways to write a binary of a string: `#"abc"` → `#B("abc")`.
- An escape in a string and the character it stands for: `"a\nb"` → the same string with a real line break. Rosetta reads `\n`, `\t`, `\\` and `\"`, and a string with any other escape keeps its spelling.
- The two ways to write a character: `#\x41;` → `#\A`.
- Number spelling: `#x1F` → `31`, `#16r1F` → `31`, `#b101` → `5`, `#o17` → `15` and `1.50` → `1.5`. `1` and `1.0` stay apart.
