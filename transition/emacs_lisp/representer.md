# How Rosetta differs from the original Emacs Lisp representer

Emacs Lisp had no representer of its own, so the track used Basic. These are the Emacs Lisp-specific changes from Basic:

- **Line breaks no longer make a difference.** For example, `(defun f (n) (* n 2))` on one line and the same function over two lines used to get different representations, and now generate the same representation.
- **Rosetta renames every name the solution defines, including quoted symbols.** Basic renamed none. Rosetta renames the names of functions, macros, methods, global variables, aliases, errors, structures and classes with their slots and accessors, and every parameter and local variable (bound by `let`, `let*`, `if-let`, `when-let*`, `dolist`, `dotimes`, `seq-let`, `cl-flet`, `cl-labels`, `cl-loop`, `condition-case` and the others). It renames a quoted symbol with the same name too, such as the feature in `(provide 'two-fer)`. For example, `(defun double (n) (* n 2))` followed by `(provide 'double)`, and `(defun twice (m) (* m 2))` followed by `(provide 'twice)`, now generate the same representation.
- **`require` forms make no difference.** Rosetta drops them, as imports. Basic kept them. For example, `(require 'cl-lib)` followed by `(defun f (n) n)`, and `(defun f (n) n)` on its own, now generate the same representation.
- **A quote mark is the same as the list the reader turns it into.** For example, `(mapcar 'car x)` and `(mapcar (quote car) x)` now generate the same representation, and so do `#'car` and `(function car)`.
- **The empty list and `nil` are the same.** For example, `(defun f () ())` and `(defun f () nil)` now generate the same representation. The Emacs Lisp reader reads `()` as `nil`.
- **Every Emacs Lisp solution will get a new representation**, because Emacs Lisp's version goes from Basic's 5 to 6.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

The Emacs Lisp reader reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic kept each of them as it was written.

- Number syntax: `1.` → `1`, `+7` → `7`, `#x1F` → `31`, `#b11` → `3`, `#o17` → `15`, `#24r1k` → `44`, `1.50` → `1.5` and `1e3` → `1000.0`. An integer stays apart from a float, so `1` and `1.0` stay apart.
- An escape in a string and the text it stands for: `"a\nb"` → a string with a real line break, and `"a\` followed by a line break and `b"` → `"ab"`. An escape that Rosetta doesn't read keeps its spelling.
- Character spelling: `?\(` → `?(`, `?\x41` → `?A`, and `? ` → `?\s`. A character stays apart from the number it reads as, so `?a` and `97` stay apart.
- A quote mark and its list: `'x` → `(quote x)`, and `#'car` → `(function car)`.
- The empty list: `()` → `nil`.
