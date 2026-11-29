# How Rosetta differs from the original Perl representer

Perl had no representer of its own, so it used Basic, which splits the code into tokens and renames nothing.
These are the Perl-specific changes:

- **The names chosen by the student no longer matter.** Rosetta renames the packages and classes, the subs and methods, the constants from `use constant`, the labels, and the variables declared with `my`, `our`, `state`, `field`, a `for` loop or a signature. Perl's own variables, such as `$_`, `@_`, `$a` and `@ISA`, keep their names, and so do hash keys and the functions that come from a module. For example, `my ($year) = @_; return $year % 4 == 0` and `my ($y) = @_; return $y % 4 == 0` used to get different representations, and now generate the same representation.
- **Line breaks, the last `;` in a block and a trailing `,` no longer matter.** For example, `sub f { return "Ding!"; }` over three lines and `sub f { return "Ding!" }` on one line now generate the same representation.
- **`use strict`, `use warnings` and the export lists no longer matter.** This also covers `no strict`, `no warnings`, `use lib`, every `use` or `require` of a module, and `our @EXPORT`, `our @EXPORT_OK` and `our %EXPORT_TAGS`. The other pragmas still count, such as `use v5.38`, `use feature`, `use experimental`, `use integer` and `use constant`, because they change how Perl reads the code. For example, a package with `use strict; use warnings; use Exporter 'import'; our @EXPORT_OK = qw(f);` before `sub f { 1 }` now generates the same representation as the same package without those lines. These lines only turn on checks and list exports, so they say nothing about the solution's approach.
- **Brackets around a call's arguments no longer matter.** For example, `print("hi")` and `print "hi"` now generate the same representation, and so do `$obj->name()` and `$obj->name`.
- **`foreach` and `for` are the same.** For example, `foreach my $x (@w) { print $x }` and `for my $x (@w) { print $x }` now generate the same representation. Perl reads the two words as the same keyword.
- **Strings written in different ways are the same.** Single quotes, double quotes, `q{}`, `qq{}`, a heredoc, a `qw()` list and a word before `=>` all generate the same representation as the same strings in quotes. A double-quoted string reads its `\n`, `\t`, `\r`, `\\`, `\"`, `\$` and `\@` escapes, and any other escape keeps its spelling. For example, `return 'Ding!'` and `return "Ding!"` now generate the same representation, and so do `my @w = qw(a b)` and `my @w = ('a', 'b')`.
- **Numbers written in different ways are the same.** For example, `return 1_000` and `return 1000` now generate the same representation, and so do `0x1F` and `31`. `1.0` and `1` are still different, because Perl stores them in different ways.
- **An arrow between subscripts no longer matters.** For example, `$x->[0]->[1]` and `$x->[0][1]` now generate the same representation.
- **The spelling of a regular expression no longer matters.** For example, `m/a/` and `/a/` now generate the same representation, and so do `y/a/b/` and `tr/a/b/`, and `/a/ix` and `/a/xi`.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

Perl's parser reads each of these pairs as the same program, so Rosetta gives them one representation.

- Quote style: `'Ding!'` → `"Ding!"`, `q{you}` → `'you'`, `qq{you}` → `"you"`, and `'$5'` → `"\$5"`.
- An escaped quote: `'it\'s'` → `"it's"`.
- A heredoc and the same string in quotes: `<<END` with the line `hi` → `"hi\n"`.
- A word list: `qw(a b)` → `("a", "b")`.
- A word quoted by `=>` or a hash subscript: `(a => 1)` → `("a" => 1)`, and `$h{key}` → `$h{"key"}`.
- A fat comma: `(a => 1)` → `("a", 1)`.
- Number syntax: `1_000` → `1000`, `0x1F` → `31`, `017` → `15`, `0b101` → `5`, `1.50` → `1.5` and `1e3` → `1000.0`.
- Brackets that only group: `($a * $b) + $c` → `$a * $b + $c`. The brackets of a list assignment, such as `my ($x) = @_`, and of a repeated list, such as `(0) x 5`, stay, because they change what the code does.
- Brackets around a function's arguments: `print("hi")` → `print "hi"`.
- A `;` after the last statement of a block: `{ return 1; }` → `{ return 1 }`.
- A trailing comma after the last item: `(1, 2,)` → `(1, 2)`.
- An arrow between subscripts: `$x->[0]->[1]` → `$x->[0][1]`.
- `foreach` and `for`: `foreach my $x (@_)` → `for my $x (@_)`.
- The spelling of a regular expression: `m/a/` → `/a/`, `m{a}` → `/a/`, `y/a/b/` → `tr/a/b/`, and the order of its flags, `/a/ix` → `/a/xi`.
