# How Rosetta differs from the original F# representer

[suggestions.md](./suggestions.md) lists further changes for the maintainers to discuss.

These are the F#-specific changes:

- **Types and record fields defined by the solution are renamed.** The original representer kept their names. For example, `type Coach = { Name: string }` and `type Trainer = { Title: string }`, each used the same way, used to get different representations, and now generate the same representation. The names a student picks make no difference to how the solution works.
- **`else if` and `elif` are the same.** For example, `if x > 0 then "pos" else if x < 0 then "neg" else "zero"` and the same code with `elif` now generate the same representation. F# reads `elif` as short for `else if`.
- **Verbatim and triple-quoted strings are the same as ordinary strings.** For example, `@"ab"` and `"ab"` used to get different representations, and so did `"""a"b"""` and `"a\"b"`. Now each pair generates the same representation. F# reads each pair as the same string.
- **Brackets around a tuple or a single argument no longer matter.** For example, `let t = (1, 2)` and `let t = 1, 2` now generate the same representation, and so do `g(x)` and `g x`. F#'s parser reads each pair as the same code.
- **Every F# file the student submits counts.** The original representer only read the file named after the exercise, such as `Bandwagoner.fs`, so a solution with an extra `Helpers.fs` used to generate the same representation as one without it. Now they're different. The extra file can hold code the solution uses, so the two solutions may work differently.
- **A verbatim string with `""` inside it now gets a representation.** The original representer crashed on `let s = @"a""b"`. Now it generates the same representation as `let s = "a\"b"`.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

F#'s parser reads each of these pairs as the same program, so Rosetta gives them one representation.
The original representer did the same for escapes, number spelling, the `|` before the first case and the separators in a list, because it printed the code again with Fantomas.

- Quote style: `@"a""b"` → `"a\"b"`, and `"""a"b"""` → `"a\"b"`.
- An escape and the character it stands for: `"\x41"` → `"A"`, and `"B"` → `"B"`.
- Number syntax: `1_000` → `1000`, `0x1F` → `31`, `0b11` → `3`, `010` → `10` and `1.50` → `1.5`.
- Brackets that only group: `(a * b) + c` → `a * b + c`.
- Brackets around a tuple: `(1, 2)` → `1, 2`.
- Brackets around a single argument: `g(x)` → `g x`.
- `else if` and `elif`: `if a then 1 else if b then 2 else 3` → `if a then 1 elif b then 2 else 3`.
- A `|` before the first case: `type Shape = | Circle | Square` → `type Shape = Circle | Square`, and the same before the first case of a `match`.
- Separators in a list: `[1; 2; 3]` → the items on separate lines, and `[1; 2; 3;]` → `[1; 2; 3]`.
