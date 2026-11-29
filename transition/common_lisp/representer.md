# How Rosetta differs from the original Common Lisp representer

These are the Common Lisp-specific changes:

- **Rosetta renames every name the solution defines.** These are functions, macros, methods, global variables, structures and their slots, classes with their slots and accessors, local bindings (`let`, `flet`, `labels`, `dolist`, `multiple-value-bind` and the others), loop variables and condition handlers' variables. The original representer only renamed the package, its exports, and the names and parameters of `defun`. For example, `(defun f (x) (let ((y x)) y))` and `(defun f (x) (let ((z x)) z))` used to get different representations, and now generate the same representation. So do `(defvar *a* 1)` and `(defvar *b* 1)`.
- **Docstrings no longer matter.** The original representer recorded whether each `defun` had one. For example, `(defun f (x) "Doc." x)` and `(defun f (x) x)` now generate the same representation. A docstring only documents the function, and doesn't change what it does.
- **The `:use`, `:export` and `:import-from` options of `defpackage` no longer matter**, like `require`, `export`, `import` and `use-package` forms. The original representer kept them. For example, `(defpackage :leap (:use :cl) (:export :leap-year-p))` and `(defpackage :leap (:use :common-lisp))` now generate the same representation. They only make names available.
- **A loop's `for` and `with` clauses keep only their variable, so their bounds no longer matter.** The original representer kept the whole clause. For example, `(loop for i from 0 below n sum i)` and `(loop for i from 1 to n sum i)` now generate the same representation. Rosetta keeps only each clause's variable for now, and [suggestions.md](./suggestions.md) proposes keeping the bounds too.
- **`'()`, `'nil`, `()` and `nil` are the same, and so are `#'(lambda ...)` and `(lambda ...)`.** The original representer kept these apart. For example, `(defun f () '())` and `(defun f () nil)` now generate the same representation. Common Lisp's reader reads each pair as the same value.
- **`cl:car` and `car` are the same, and so are `:common-lisp` and `:cl`, and `#:name` and `:name`.** For example, `(defpackage #:sublist ...)` and `(defpackage :sublist ...)` now generate the same representation. Each pair names the same symbol or package.
- **Numbers are written as their values.** For example, `#x1F` and `31` now generate the same representation, and so do `2/4` and `1/2`. A float with an exponent marker other than `e`, such as `1.0d0`, keeps its text. Common Lisp's reader reads each pair as the same value.
- **The options left in a `defpackage` are sorted by their code.** The original representer sorted them by their keyword. Either way, two packages with the same options in a different order generate the same representation.
- **Every Lisp file the student submits counts.** The original representer only read `<exercise>.lisp`. For example, a solution with `leap.lisp` and an extra `helpers.lisp`, and a solution with the same `leap.lisp` and no `helpers.lisp`, used to generate the same representation. Now they're different. The extra file can hold code that the solution uses, so a mentor might comment on it.
- **A `#.` form now gets a representation**, like any other code. The original representer refused it, because SBCL's reader would run it. For example, `(defun f () #.(+ 1 2))` used to have no representation, and now has one.
- **A solution with a syntax error gets Basic's representation.** The original representer gave SBCL's reader error as the representation. For example, `(defun f (x) x`, with its missing bracket, used to get a reader error, and now gets a representation that starts `basic`. Basic's representation still groups the solutions that have the same code.
- **A keyword gets the same placeholder as a name defined by the solution with the same text.** For example, in `(defpackage :twofer (:export :twofer))` and `(defun twofer () 1)`, `:twofer` and `twofer` get one placeholder. The keyword in `:export` names the function, so the two need the same placeholder.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

Common Lisp's reader reads each of these pairs as the same forms, so Rosetta gives them one representation.

- Symbol case: `(CAR x)` → `(car x)`, and `:Key` → `:key`.
- A quote mark and the form it stands for: `'(1 2)` → `(quote (1 2))`, and `#'car` → `(function car)`.
- `#'` before a lambda: `#'(lambda (y) y)` → `(lambda (y) y)`.
- Syntactic sugar for `nil`: `NIL`, `()`, `'()` and `'nil` → `nil`.
- The `cl` package on a symbol: `cl:car` and `common-lisp:car` → `car`.
- The name of the standard package: `:common-lisp` → `:cl`.
- `#:` before a keyword: `#:p` → `:p`.
- An optional parameter with no default: `&optional (n nil)` and `&optional (n)` → `&optional n`.
- An escape in a string and the character it stands for: `"a\b"` → `"ab"`.
- Number syntax: `#x1F` → `31`, `#b101` → `5`, `#o17` → `15`, `+7` → `7`, `7.` → `7`, `2/4` → `1/2`, `4/2` → `2`, `1.50` → `1.5` and `1e3` → `1000.0`.
