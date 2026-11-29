# How Rosetta differs from the original Raku representer

The original Raku representer printed Rakudo's AST of each solution file, and replaced each name in it with a placeholder.
These are the Raku-specific changes:

- **Names that the solution doesn't define keep their names.** The original representer replaced every name in the AST, including `say`, `export` and `return`. For example, `sub f($x) { say $x }` and `sub f($x) { put $x }` used to generate the same representation, because `say` and `put` both became placeholders. Now they're different, because `say` and `put` print values in different ways. We rename the names the solution defines: its subs, methods, classes, modules, constants, variables and parameters.
- **A variable's sigil stays part of its name.** For example, `$count` and a sub called `count` are two different names, because Raku keeps variables and subs apart.
- **A public attribute and a named parameter keep their names**, because callers use them. For example, `has $.size` and `has $.width` get different representations, and so do `sub f(:$size)` and `sub f(:$width)`.
- **Pod blocks are dropped with the comments.** For example, a solution with a `=begin pod` block now generates the same representation as the same solution without it.
- **A pragma stays, although we drop the other imports**, because a pragma changes how the code runs. For example, `use v6;` followed by `my $x = 1;` gets a different representation from `my $x = 1;` on its own. `use`, `need`, `require` and `import` of a module are dropped.
- **A statement modifier is the same as the block it stands for.** For example, `say $x if $y` and `if $y { say $x }` now generate the same representation, and the same goes for `unless` and `for`.
- **A plain string is written as its value.** A string in single quotes, ‘’ or double quotes now generates the same representation as the same text in other quotes, so `'a'` and `"a"` are the same. A string with interpolation, or with an escape other than `\n`, `\t` and the escaped quotes, sigils and brackets, keeps its structure.
- **A heredoc's indentation is removed**, up to the indentation of its closing line, as Raku does. For example, a heredoc with `    hello` and `    END` now generates the same representation as one with `hello` and `END`.
- **A Rat is written as its value, and a Num keeps its text.** For example, `1.50` and `1.5` now generate the same representation. `1e3` and `1000e0` still get different representations.
- **Every Raku file the student submits counts.** The original representer only read the files listed in the exercise's `.meta/config.json`.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

Raku's parser reads each of these pairs as the same program, so Rosetta gives them one representation.

- Quote style: `'you'` → `"you"`, and `‘you’` → `'you'`.
- An escape and the character it stands for: `'it\'s'` → `"it's"`, and `"a\$b"` → `'a$b'`.
- Number syntax: `1_000` → `1000`, `0x1F` → `31` and `1.50` → `1.5`.
- Brackets that only group: `($a * $b) + $c` → `$a * $b + $c`.
- A statement modifier and its block: `say $x if $y;` → `if $y { say $x }`, and the same for `unless` and `for`.
- A `;` after the last statement: `say 1;` → `say 1`, and `{ say $x; }` → `{ say $x }`.
