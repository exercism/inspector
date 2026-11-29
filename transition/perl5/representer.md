Rosetta replaces Basic, the token-based representation that Perl used before, because Perl had no representer of its own.
[The README](../README.md#representer) lists the differences that apply to every language.

- The names of packages, subs, constants, labels and variables chosen by the student make no difference.
- Line breaks, the `;` after the last statement of a block and a trailing `,` make no difference.
- `use strict`, `use warnings` and the export lists make no difference.
- Brackets around a call's arguments, `foreach` and `for`, and the spellings of a regular expression share a representation.
- Each string and number is written as its value, so `'a'` and `"a"`, `qw(a b)` and `('a', 'b')`, and `1_000` and `1000` share a representation.

## Solutions that now share a representation

- The names defined by the solution make no difference. These are its packages and classes, its subs and methods, the constants from `use constant`, its labels, and the variables declared with `my`, `our`, `state`, `field`, a `for` loop or a signature. Perl's own variables, such as `$_`, `@_`, `$a` and `@ISA`, keep their names, and so do hash keys and the functions that come from a module.
  `my ($year) = @_; return $year % 4 == 0` and `my ($y) = @_; return $y % 4 == 0` were two representations. Now they're one.
- Line breaks make no difference, and nor do the `;` after the last statement of a block and a `,` after the last item of a list.
  `sub f { return "Ding!"; }` over three lines and `sub f { return "Ding!" }` on one line were two representations. Now they're one.
- `use strict`, `use warnings`, `no strict`, `no warnings`, `use lib` and every `use` or `require` of a module make no difference, and nor do the export lists `our @EXPORT`, `our @EXPORT_OK` and `our %EXPORT_TAGS`. The other pragmas stay, such as `use v5.38`, `use feature`, `use experimental`, `use integer` and `use constant`, because they change how Perl reads the code.
  A package with `use strict; use warnings; use Exporter 'import'; our @EXPORT_OK = qw(f);` before `sub f { 1 }`, and the same package with only `sub f { 1 }`, were two representations. Now they're one.
- Brackets around a function's or method's arguments make no difference.
  `print("hi")` and `print "hi"` were two representations. Now they're one. The same goes for `$obj->name()` and `$obj->name`.
- `foreach` and `for` share a representation.
  `foreach my $x (@w) { print $x }` and `for my $x (@w) { print $x }` were two representations. Now they're one.
- Each string is written as its value. Single quotes, double quotes, `q{}`, `qq{}`, a heredoc, a `qw()` list and a word before `=>` all share a representation with the same strings in quotes. A double-quoted string reads its `\n`, `\t`, `\r`, `\\`, `\"`, `\$` and `\@` escapes, and keeps the code it interpolates. Any other escape keeps its spelling.
  `return 'Ding!'` and `return "Ding!"` were two representations. Now they're one, and so are `my @w = qw(a b)` and `my @w = ('a', 'b')`.
- Each number is written as its value. Perl stores an integer and a decimal in different ways, so `1.0` and `1` stay apart.
  `return 1_000` and `return 1000` were two representations. Now they're one, and so are `0x1F`, `017`, `0b11111` and `31`.
- An arrow between subscripts makes no difference.
  `$x->[0]->[1]` and `$x->[0][1]` were two representations. Now they're one.
- The spelling of a regular expression makes no difference, and nor does the order of its flags.
  `m/a/` and `/a/` were two representations. Now they're one, and so are `y/a/b/` and `tr/a/b/`, and `/a/ix` and `/a/xi`.

## Spellings that share a representation

Perl's parser reads each of these pairs as the same program, so Rosetta gives them one representation.

- Quote style: `'Ding!'` → `"Ding!"`, `q{you}` → `'you'`, `qq{you}` → `"you"`, and `'$5'` → `"\$5"`.
- An escaped quote: `'it\'s'` → `"it's"`.
- A heredoc and the same string in quotes: `<<END` with the line `hi` → `"hi\n"`.
- A word list: `qw(a b)` → `("a", "b")`.
- A word quoted by `=>` or a hash subscript: `(a => 1)` → `("a" => 1)`, and `$h{key}` → `$h{"key"}`.
- A fat comma: `(a => 1)` → `("a", 1)`.
- Number spelling: `1_000` → `1000`, `0x1F` → `31`, `017` → `15`, `0b101` → `5`, `1.50` → `1.5` and `1e3` → `1000.0`.
- Brackets that only group: `($a * $b) + $c` → `$a * $b + $c`. The brackets of a list assignment, such as `my ($x) = @_`, and of a repeated list, such as `(0) x 5`, stay, because they change what the code does.
- Brackets around a function's arguments: `print("hi")` → `print "hi"`.
- A `;` after the last statement of a block: `{ return 1; }` → `{ return 1 }`.
- A trailing comma after the last item: `(1, 2,)` → `(1, 2)`.
- An arrow between subscripts: `$x->[0]->[1]` → `$x->[0][1]`.
- `foreach` and `for`: `foreach my $x (@_)` → `for my $x (@_)`.
- The spelling of a regular expression: `m/a/` → `/a/`, `m{a}` → `/a/`, `y/a/b/` → `tr/a/b/`, and the order of its flags, `/a/ix` → `/a/xi`.
