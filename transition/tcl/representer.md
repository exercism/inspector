# How Rosetta differs from the original Tcl representer

Tcl had no representer of its own, so the track used Basic. These are the Tcl-specific changes from Basic:

- **Rosetta renames every name the solution defines, wherever it appears as a word or a variable.** Basic renamed none. Tcl passes variables by name, so Rosetta finds the names in the commands that create them: `set`, the procedures of `proc` and their parameters, the variables of `foreach`, `lmap` and `dict for`, `lappend`, `append`, `incr`, `lassign`, `scan`, `gets`, `upvar`, `array set`, the `dict` commands that change a variable, `variable` and `my variable`, the match variables of `regexp` and `regsub`, the variables of `catch` and of `try`'s handlers, `namespace eval`, and the classes, methods and constructor parameters of `oo::class`. For example, `proc isLeap {year} { expr {$year % 4 == 0} }` and `proc leap {y} { expr {$y % 4 == 0} }` used to get different representations, and now generate the same representation. A parameter called `args` keeps its name, because it takes the rest of the arguments.
- **Line breaks, line continuations and the `;` between commands make no difference.** For example, `set a 1; set b 2` and the two commands on two lines now generate the same representation.
- **A word is written as its value wherever nothing is substituted into it.** For example, `set a "abc"` and `set a abc` now generate the same representation, and so do `set a {a b}` and `set a a\ b`. A word that holds variables or commands keeps them, with the text between them written as values, so `puts "a$b"` and `puts a$b` generate the same representation too.
- **Rosetta reads only some escapes.** It reads `\n`, `\t` and `\r`, and a backslash before a character that isn't a letter or a digit, which stands for that character. Any other escape keeps its text. For example, `puts "\x41"` and `puts A` stay apart.
- **A word in braces that could be a script is kept as a script**, so spacing inside it makes no difference.
- **An expression in braces and one without them stay apart**, because Tcl substitutes into an unbraced expression before `expr` reads it. For example, `expr {$a + 1}` and `expr $a + 1` stay apart. Inside an expression, brackets that only group make no difference, and each number is written as its value, so `expr {0x1F}` and `expr {31}` now generate the same representation. An integer and a decimal stay apart.
- **The `package require` and `namespace import` commands make no difference**, because Rosetta drops them as imports.
- **Every Tcl solution will get a new representation**, because Tcl's version goes from Basic's 5 to 6.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

Tcl's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic kept each of them as it was written.

- Quotes and braces around a word with nothing substituted into it: `"abc"` → `abc`, `{a b}` → `"a b"`, `{}` → `""`, and `{$a}` → `"\$a"`.
- Quotes around a word with substitutions: `"a$b"` → `a$b`, and `"$b"` → `$b`.
- An escape and the character it stands for: `"a\tb"` → the string with a real tab, `"\-"` → `-`, and `a\ b` → `"a b"`.
- Braces around a variable's name: `${count}` → `$count`.
- A `;` and a line break between commands: `set a 1; set b 2` → the two commands on two lines.
- A backslash and a line break, which continue a command: `puts a \` and `b` on the next line → `puts a b`.
- The optional `then` and `else` of `if`: `if {$a} then {b} else {c}` → `if {$a} {b} {c}`.
- Braces around a list of one name: `proc f a {}` → `proc f {a} {}`, and `foreach x $l {}` → `foreach {x} $l {}`.
- Brackets that only group in an expression: `expr {($a * $b) + 1}` → `expr {$a * $b + 1}`.
- Number spelling in an expression: `0x1F` → `31`, `0b101` → `5`, `0o17` → `15`, `.5` → `0.5` and `1e3` → `1000.0`.
