Rosetta replaces `exercism/fsharp-representer` for F#.
[The README](../README.md#representer) lists the differences that apply to every language.
[suggestions.md](./suggestions.md) lists further changes for the maintainers to discuss.

- The names of types and record fields defined by the solution are renamed.
- `else if` and `elif` make no difference.
- Verbatim and triple-quoted strings share a representation with ordinary strings.
- Brackets around a tuple or a single argument make no difference.
- Rosetta reads every F# file in the solution.
- A verbatim string with `""` inside it now gets a representation.

## Solutions that now share a representation

- Rosetta renames the types and record fields defined by the solution. The old representer kept their names.
  `type Coach = { Name: string }` and `type Trainer = { Title: string }`, each used the same way, were two representations. Now they're one.
- `else if` and `elif` share a representation.
  `if x > 0 then "pos" else if x < 0 then "neg" else "zero"` and the same code with `elif` were two representations. Now they're one.
- A verbatim string and a triple-quoted string share a representation with the ordinary string they stand for.
  `@"ab"` and `"ab"` were two representations, and so were `"""a"b"""` and `"a\"b"`. Now each pair is one.
- Brackets around a tuple or around a single argument make no difference.
  `let t = (1, 2)` and `let t = 1, 2` were two representations, and so were `g(x)` and `g x`. Now each pair is one.

## Solutions that no longer share a representation

- Rosetta reads every F# file that the student submitted. The old representer only read the file named after the exercise, such as `Bandwagoner.fs`.
  A solution with `Bandwagoner.fs` and an extra `Helpers.fs`, and a solution with the same `Bandwagoner.fs` and no `Helpers.fs`, were one representation. Now they're two.

## Solutions that now get a representation

- A solution with a verbatim string that holds `""` now gets a representation. The old representer crashed on it.
  `let s = @"a""b"` had no representation. Now it shares one with `let s = "a\"b"`.

## Spellings that share a representation

F#'s parser reads each of these pairs as the same program, so Rosetta gives them one representation.
The old representer did the same for escapes, number spelling, the `|` before the first case and the separators in a list, because it printed the code again with Fantomas.

- Quote style: `@"a""b"` → `"a\"b"`, and `"""a"b"""` → `"a\"b"`.
- An escape and the character it stands for: `"\x41"` → `"A"`, and `"B"` → `"B"`.
- Number spelling: `1_000` → `1000`, `0x1F` → `31`, `0b11` → `3`, `010` → `10` and `1.50` → `1.5`.
- Brackets that only group: `(a * b) + c` → `a * b + c`.
- Brackets around a tuple: `(1, 2)` → `1, 2`.
- Brackets around a single argument: `g(x)` → `g x`.
- `else if` and `elif`: `if a then 1 else if b then 2 else 3` → `if a then 1 elif b then 2 else 3`.
- A `|` before the first case: `type Shape = | Circle | Square` → `type Shape = Circle | Square`, and the same before the first case of a `match`.
- Separators in a list: `[1; 2; 3]` → the items on separate lines, and `[1; 2; 3;]` → `[1; 2; 3]`.
