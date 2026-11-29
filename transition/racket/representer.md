# How Rosetta differs from the original Racket representer

Racket had no representer of its own, so it used Basic, the token-based representation.
These are the Racket-specific changes from Basic:

- **The names defined by the solution no longer matter.** These are functions and their parameters, global and local definitions, `let` and loop variables, `for/fold` accumulators, the names bound by `match` patterns, macros defined with `define-syntax-rule`, structures and their fields, and classes with their fields and methods. A name the solution doesn't define keeps its name, such as `string-upcase`. For example, `(define (leap? year) (zero? (modulo year 4)))` and `(define (f y) (zero? (modulo y 4)))` used to get different representations, and now generate the same representation. So do `(struct point (x y))` and `(struct pt (a b))`.
- **`require` and `require/typed` count as imports.** For example, `(require racket/list)` followed by `(define x 1)` now generates the same representation as `(define x 1)` on its own. A `provide` stays, because it isn't an import.
- **Line breaks, `#|...|#` blocks and forms commented out with `#;` no longer matter.** For example, `(define x 1)` and `(define x #;(old) 1)` now generate the same representation.
- **The kind of bracket no longer matters**, because Racket reads `()`, `[]` and `{}` as the same list. For example, `(let ([x 1]) x)` and `(let ((x 1)) x)` used to get different representations, and now generate the same representation.
- **A quote mark and the form it stands for are the same.** For example, `'a` and `(quote a)` now generate the same representation, and so do `` `x `` and `(quasiquote x)`.
- **The spellings of a boolean or a character no longer matter.** For example, `#true` and `#t` now generate the same representation, and so do `#\linefeed` and `#\newline`.
- **A string is written as its value.** Its `\n`, `\t`, `\"`, `\\` and other one-letter escapes are read, so a here string and a string with the same text now generate the same representation. Any other escape stays as it is written.
- **A number is written as its value, and exact numbers stay apart from inexact ones.** For example, `2/4` and `1/2` now generate the same representation. `1` and `1.0` still get different representations, because Racket reads `1` as exact and `1.0` as inexact.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

Racket's reader reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic kept each of them as written.

- The kind of bracket: `[name "you"]` → `(name "you")`, and `{list 1}` → `(list 1)`.
- A quote mark and the form it stands for: `'a` → `(quote a)`, and `` `(a ,b) `` → `(quasiquote (a (unquote b)))`.
- Boolean spelling: `#true` → `#t`, and `#F` → `#f`.
- Character spelling: `#\linefeed` → `#\newline`, `#\null` → `#\nul`, `#\ ` → `#\space`, `#\101` → `#\A` and `#\u41` → `#\A`.
- A here string and the string with the same text: `#<<END` with the line `a"b` → `"a\"b"`.
- Number syntax: `#x1F` → `31`, `#b11` → `3`, `1.50` → `1.5`, `1.` → `1.0`, `1e3` → `1000.0`, `2/4` → `1/2` and `4/2` → `2`.
- The case of a hash's kind: `#HASH((a . 1))` → `#hash((a . 1))`.
