# How Rosetta differs from the original Gleam representer

The original representer worked on the text. It joined the solution's files, removed blank lines and the spaces at the end of each line, and kept everything else as written.
[suggestions.md](./suggestions.md) lists further changes for the maintainers to discuss.

These are the Gleam-specific changes:

- **Spacing and line breaks no longer matter.** For example, `Black  -> 0` and `Black -> 0` used to get different representations, and now generate the same representation. The same goes for a function body on one line and the same body over three lines. Gleam's parser reads both as the same code.
- **A module name given with `as` in an import is the same as the full name.** For example, `l.length(xs)` after `import gleam/list as l` and `list.length(xs)` after `import gleam/list` now generate the same representation. Both call the same function from the same module.
- **A labelled argument without a value is the same as one written in full**, because Gleam reads them the same way. For example, `Person(age:)` and `Person(age: age)` now generate the same representation, and the same goes for a labelled field in a pattern.
- **A comma after the last item no longer matters.** For example, `list.length(xs,)` and `list.length(xs)` now generate the same representation, and so do `[1, 2,]` and `[1, 2]`. Gleam's parser ignores the comma.
- **Every Gleam file the student submits counts.** The original representer only read the files listed in the exercise's `.meta/config.json`, so a solution with an extra `src/helper.gleam` used to generate the same representation as one without it. Now they're different. The extra file can hold code the solution uses, so the two solutions may work differently.
- **Labels and type variables keep their names.** We rename every other name the solution defines. For example, in `pub fn greet(name person: String)`, the label `name` stays and `person` becomes a placeholder, and the `a` in `List(a)` stays. The original representer kept every name, so these names still group solutions as they did before.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

Gleam's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
The original representer kept each of them as written.

- An escape and the character it stands for: `"\u{41}"` → `"A"`, and `"a\nb"` → the string with a real line break.
- Number syntax: `1_000` → `1000`, `0x3E8` → `1000`, `0b11` → `3`, `0o10` → `8`, `1.50` → `1.5` and `1.0e3` → `1000.0`.
- A trailing comma after the last item: `[1, 2,]` → `[1, 2]`, and `g(a, b,)` → `g(a, b)`.
- A labelled argument without a value: `g(age:)` → `g(age: age)`.
