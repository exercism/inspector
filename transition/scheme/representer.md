# How Rosetta differs from the original Scheme representer

Scheme had no representer of its own, so the track used Basic. These are the Scheme-specific changes from Basic:

- **Rosetta renames every kind of name the solution defines.** Basic renamed none. Rosetta renames the names and parameters of `define`, `define*` and `lambda`, the variables of `let`, `let*`, `letrec`, named `let`, `let-values`, `receive`, `define-values` and `do`, the variable of a `guard`, the names of a record type (its type, constructor, predicate, fields, accessors and modifiers), and macros with their pattern variables. For example, `(define (leap? year) (zero? (modulo year 4)))` and `(define (leap-year? y) (zero? (modulo y 4)))` used to get different representations, and now generate the same representation.
- **Line breaks make no difference.** Basic kept them. For example, `(define (f x) (* x 2))` on one line and the same function with `(* x 2)` on a line of its own used to get different representations, and now generate the same representation.
- **Square brackets are the same as round ones**, as the reader reads them. For example, `(let ([x 1]) x)` and `(let ((x 1)) x)` now generate the same representation.
- **A quote mark is the same as the form it stands for.** For example, `'x` and `(quote x)` now generate the same representation, and the same goes for `` ` ``, `,`, `,@`, `#'` and the other quote marks.
- **Characters and booleans are written as their values.** For example, `#\Space` and `#\space` now generate the same representation, and so do `#true` and `#t`.
- **Exact and inexact numbers stay apart.** `#x1F` and `31` now generate the same representation, but `1` and `1.0` stay apart, and a rational such as `1/2` keeps its text.
- **A string keeps its text if it has a rare escape.** Rosetta reads `\n`, `\\` and `\"`, so `"a\nb"` and a string with a real line break generate the same representation. A string with any other escape keeps its text.
- **A datum commented out with `#;` makes no difference**, as other comments don't. For example, `(define (f x) #;(display x) x)` and `(define (f x) x)` now generate the same representation.
- **`import`, `use-modules`, `define-module` and `export` forms make no difference**, because Rosetta drops them as imports.
- **Every Scheme solution will get a new representation**, because Scheme's version goes from Basic's 5 to 7.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

Scheme's reader reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic kept each of them as it was written.

- Square and round brackets: `(let ([x 1]) x)` → `(let ((x 1)) x)`.
- A quote mark and its form: `'x` → `(quote x)`, `` `(a ,y) `` → `(quasiquote (a (unquote y)))`, and `,@y` → `(unquote-splicing y)`.
- An escape in a string and the character it stands for: `"a\nb"` → the string with a real line break.
- The case of a character's name: `#\Space` → `#\space`, and `#\NEWLINE` → `#\newline`.
- Boolean spelling: `#true` → `#t`, and `#false` → `#f`.
- Number syntax: `#x1F` → `31`, `#b101` → `5`, `#d10` → `10`, `+7` → `7`, `1.50` → `1.5` and `1e3` → `1000.0`.
