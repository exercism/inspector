Rosetta replaces `exercism/common-lisp-representer` for Common Lisp.
[The README](../README.md#representer) lists the differences that apply to every language.

- Rosetta renames every name the solution defines, where the old representer only renamed `defun` functions, their parameters and the package.
- Docstrings and the `:use` and `:export` options of `defpackage` make no difference.
- A loop's `for` and `with` clauses keep only their variable, so their bounds make no difference.
- More spellings of the same form share a representation, such as `'()` and `nil`.
- Rosetta reads every Lisp file, and represents `#.` forms.

## Solutions that now share a representation

- Rosetta renames every name the solution defines: functions, macros, methods, global variables, structures and their slots, classes with their slots and accessors, local bindings (`let`, `flet`, `labels`, `dolist`, `multiple-value-bind` and the others), loop variables and condition handlers' variables. The old representer only renamed the package, its exports, and the names and parameters of `defun`.
  `(defun f (x) (let ((y x)) y))` and `(defun f (x) (let ((z x)) z))` were two representations. Now they're one. So were `(defvar *a* 1)` and `(defvar *b* 1)`.
- Docstrings make no difference. The old representer recorded whether each `defun` had one.
  `(defun f (x) "Doc." x)` and `(defun f (x) x)` were two representations. Now they're one.
- The `:use`, `:export` and `:import-from` options of `defpackage` make no difference, like `require`, `export`, `import` and `use-package` forms. The old representer kept them.
  `(defpackage :leap (:use :cl) (:export :leap-year-p))` and `(defpackage :leap (:use :common-lisp))` were two representations. Now they're one.
- A loop's `for` and `with` clauses keep only their variable, so their bounds make no difference. The old representer kept the whole clause.
  `(loop for i from 0 below n sum i)` and `(loop for i from 1 to n sum i)` were two representations. Now they're one.
- `'()`, `'nil`, `()` and `nil` share a representation, and so do `#'(lambda ...)` and `(lambda ...)`. The old representer kept these apart.
  `(defun f () '())` and `(defun f () nil)` were two representations. Now they're one.
- `cl:car` shares a representation with `car`, `:common-lisp` with `:cl`, and `#:name` with `:name`.
  `(defpackage #:sublist ...)` and `(defpackage :sublist ...)` were two representations. Now they're one.
- Numbers are written as their values.
  `#x1F` and `31` were two representations. Now they're one. So were `2/4` and `1/2`. A float with an exponent marker other than `e`, such as `1.0d0`, keeps its text.
- The options left in a `defpackage` are sorted by their code. The old representer sorted them by their keyword.

## Solutions that no longer share a representation

- Rosetta reads every Lisp file that the student submitted. The old representer only read `<exercise>.lisp`.
  A solution with `leap.lisp` and an extra `helpers.lisp`, and a solution with the same `leap.lisp` and no `helpers.lisp`, were one representation. Now they're two.

## Solutions that now get a representation

- A `#.` form is represented like any other code. The old representer refused it, because SBCL's reader would run it.
  `(defun f () #.(+ 1 2))` had no representation. Now it has one.
- A solution with a syntax error, such as a missing bracket, gets Basic's representation. The old representer gave SBCL's reader error as the representation.
  `(defun f (x) x` got a reader error. Now it gets a representation that starts `basic`.

## Other changes

- A keyword gets the same placeholder as a name defined by the solution with the same text.
  In `(defpackage :twofer (:export :twofer))` and `(defun twofer () 1)`, `:twofer` and `twofer` get one placeholder.

## Spellings that share a representation

Common Lisp's reader reads each of these pairs as the same forms, so Rosetta gives them one representation.

- Symbol case: `(CAR x)` → `(car x)`, and `:Key` → `:key`.
- A quote mark and the form it stands for: `'(1 2)` → `(quote (1 2))`, and `#'car` → `(function car)`.
- `#'` before a lambda: `#'(lambda (y) y)` → `(lambda (y) y)`.
- The spellings of `nil`: `NIL`, `()`, `'()` and `'nil` → `nil`.
- The `cl` package on a symbol: `cl:car` and `common-lisp:car` → `car`.
- The name of the standard package: `:common-lisp` → `:cl`.
- `#:` before a keyword: `#:p` → `:p`.
- An optional parameter with no default: `&optional (n nil)` and `&optional (n)` → `&optional n`.
- An escape in a string and the character it stands for: `"a\b"` → `"ab"`.
- Number spelling: `#x1F` → `31`, `#b101` → `5`, `#o17` → `15`, `+7` → `7`, `7.` → `7`, `2/4` → `1/2`, `4/2` → `2`, `1.50` → `1.5` and `1e3` → `1000.0`.
