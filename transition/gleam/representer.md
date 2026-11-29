Rosetta replaces `exercism/gleam-representer` for Gleam.
[The README](../README.md#representer) lists the differences that apply to every language.
[suggestions.md](./suggestions.md) lists further changes for the maintainers to discuss.

The old representer worked on the text. It joined the solution's files, removed blank lines and the spaces at the end of each line, and kept everything else as written.

- Spacing and line breaks inside the code make no difference.
- A module name given with `as` in an import shares a representation with the full name.
- A labelled argument without a value, such as `f(age:)`, shares a representation with `f(age: age)`.
- A comma after the last item makes no difference.
- Rosetta reads every Gleam file in the solution.

## Solutions that now share a representation

- Spacing and line breaks inside the code make no difference.
  `Black  -> 0` and `Black -> 0` were two representations, and so were a function body on one line and the same body over three lines. Now each pair is one.
- A module name given with `as` in an import becomes the name it stands for.
  After `import gleam/list as l`, `l.length(xs)` and `list.length(xs)` after `import gleam/list` were two representations. Now they're one.
- A labelled argument without a value is written in full, because Gleam reads both spellings the same way. The same goes for a labelled field in a pattern.
  `Person(age:)` and `Person(age: age)` were two representations. Now they're one.
- A comma after the last item makes no difference.
  `list.length(xs,)` and `list.length(xs)` were two representations, and so were `[1, 2,]` and `[1, 2]`. Now each pair is one.

## Solutions that no longer share a representation

- Rosetta reads every Gleam file that the student submitted. The old representer only read the files listed in `files.solution` in the exercise's `.meta/config.json`.
  A solution with `src/leap.gleam` and an extra `src/helper.gleam`, and a solution with the same `src/leap.gleam` and no helper, were one representation. Now they're two.

## Other changes

- The labels of a function's parameters and the type variables, such as the `a` in `List(a)`, keep their names. Every other name the solution defines is renamed.
  In `pub fn greet(name person: String)`, the label `name` stays and `person` becomes a placeholder.

## Spellings that share a representation

Gleam's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
The old representer kept each of them as written.

- An escape and the character it stands for: `"\u{41}"` → `"A"`, and `"a\nb"` → the string with a real line break.
- Number spelling: `1_000` → `1000`, `0x3E8` → `1000`, `0b11` → `3`, `0o10` → `8`, `1.50` → `1.5` and `1.0e3` → `1000.0`.
- A trailing comma after the last item: `[1, 2,]` → `[1, 2]`, and `g(a, b,)` → `g(a, b)`.
- A labelled argument without a value: `g(age:)` → `g(age: age)`.
