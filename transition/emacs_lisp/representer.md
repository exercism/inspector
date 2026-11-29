Rosetta replaces Basic for Emacs Lisp. Emacs Lisp had no representer of its own, so the track used Basic.
[The README](../README.md#representer) lists the differences that apply to every language.

- Line breaks no longer make a difference.
- Rosetta renames every name the solution defines, including quoted symbols, and Basic renamed none.
- `require` forms make no difference.
- `'x` and `(quote x)`, `#'f` and `(function f)`, and `()` and `nil` are the same.
- Strings, characters and numbers are read as their values, so `#x1F` and `31` are the same.
- Every Emacs Lisp solution will get a new representation.

## Solutions that now share a representation

- Line breaks make no difference. Basic kept them.
  `(defun f (n) (* n 2))` on one line and the same function over two lines were two representations. Now they're one.
- Rosetta renames the names of functions, macros, methods, global variables, aliases, errors, structures and classes with their slots and accessors, and every parameter and local variable (bound by `let`, `let*`, `if-let`, `when-let*`, `dolist`, `dotimes`, `seq-let`, `cl-flet`, `cl-labels`, `cl-loop`, `condition-case` and the others). It renames a quoted symbol with the same name too, such as the feature in `(provide 'two-fer)`.
  `(defun double (n) (* n 2))` followed by `(provide 'double)`, and `(defun twice (m) (* m 2))` followed by `(provide 'twice)`, were two representations. Now they're one.
- Rosetta drops `require` forms, as imports. Basic kept them.
  `(require 'cl-lib)` followed by `(defun f (n) n)`, and `(defun f (n) n)` on its own, were two representations. Now they're one.
- A quote mark shares a representation with the list that the reader turns it into.
  `(mapcar 'car x)` and `(mapcar (quote car) x)` were two representations. Now they're one, and so are `#'car` and `(function car)`.
- The empty list and `nil` share a representation.
  `(defun f () ())` and `(defun f () nil)` were two representations. Now they're one.

## Other changes

- Every Emacs Lisp solution will get a new representation, because Emacs Lisp's version goes from Basic's 5 to 6.

## Spellings that share a representation

The Emacs Lisp reader reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic kept each of them as it was written.

- Number spelling: `1.` → `1`, `+7` → `7`, `#x1F` → `31`, `#b11` → `3`, `#o17` → `15`, `#24r1k` → `44`, `1.50` → `1.5` and `1e3` → `1000.0`. An integer stays apart from a float, so `1` and `1.0` stay apart.
- An escape in a string and the text it stands for: `"a\nb"` → a string with a real line break, and `"a\` followed by a line break and `b"` → `"ab"`. An escape that Rosetta doesn't read keeps its spelling.
- Character spelling: `?\(` → `?(`, `?\x41` → `?A`, and `? ` → `?\s`. A character stays apart from the number it reads as, so `?a` and `97` stay apart.
- A quote mark and its list: `'x` → `(quote x)`, and `#'car` → `(function car)`.
- The empty list: `()` → `nil`.
