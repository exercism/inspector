Rosetta replaces Basic for Julia, because Julia had no representer of its own.
[The README](../README.md#representer) lists the differences that apply to every language.

- Line breaks and indentation make no difference.
- `for i in xs`, `for i = xs` and `for i ∈ xs` share a representation.
- `2x` and `2 * x` share a representation.
- `include("file.jl")` makes no difference, and every Julia file the student submitted counts.
- A docstring's text counts, down to a space on one of its blank lines.

## Solutions that now share a representation

- Line breaks and indentation make no difference. Basic kept each line and the width of its indentation.
  `f(x) =` with `x` on the next line and `f(x) = x` were two representations. Now they're one.
- The three ways to write a loop binding share a representation.
  `for i = 1:3` and `for i in 1:3`, with the same body, were two representations. Now they're one, and `for i ∈ 1:3` joins them.
- A number written before a name shares a representation with the multiplication.
  `y = 2x` and `y = 2 * x` were two representations. Now they're one.
- `include("file.jl")` makes no difference, as an import doesn't. Basic dropped only the lines that start with `using` or `import`.
  `include("helper.jl")` followed by `f(x) = x` and `f(x) = x` on its own were two representations. Now they're one.

## Solutions that no longer share a representation

- Rosetta reads every Julia file that the student submitted. The old representation only read the files listed in `files.solution` in the exercise's `.meta/config.json`.
  Two cater-waiter solutions with the same `cater-waiter.jl`, one of which also submitted the exercise's `sets_categories_data.jl`, were one representation. Now they're two.
- A docstring is a string, so its text counts, including the spaces on its blank lines.
  Two nucleotide-count solutions with the same code, one of which has a space on a blank line of its docstring, were one representation. Now they're two.

## Other changes

- A function that the solution adds a method to after `import Base: show` counts as defined by the solution, so it gets a placeholder. A method added with `Base.isless(a, b) = ...` keeps its name.
  In `import Base: show` and `show(io::IO, c::Clock) = print(io, c.h)`, `show` gets a placeholder.

## Spellings that share a representation

Julia's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic gave each pair two representations.

- Quote style: `"""you"""` → `"you"`. A triple-quoted string that spans lines keeps its text as written, because Julia removes its indentation.
- An escape and the character it stands for: `"\u41"` → `"A"`, and `'\u41'` → `'A'`. A character stays apart from a string with the same text, and prefixed strings, such as `r"a"` and `raw"a"`, keep their text.
- Brackets around an interpolated name: `"a$(b)"` → `"a$b"`.
- Number spelling: `1_000` → `1000`, `1.50` → `1.5`, `1.` → `1.0` and `1e3` → `1000.0`. Hexadecimal, octal and binary integers and `Float32`s keep their text, because their spelling sets their type, so `0x1F` and `31` stay apart.
- Brackets that only group: `(a * b) + c` → `a * b + c`.
- A trailing comma after the last item: `[1, 2,]` → `[1, 2]`, `(1, 2,)` → `(1, 2)` and `f(a, b,)` → `f(a, b)`.
- A `;` at the end of a statement: `a = 1;` → `a = 1`. The `;` before keyword arguments and the `;` in a matrix stay.
- The operator of a loop binding: `for i = 1:3` → `for i in 1:3`, and `for i ∈ 1:3` → `for i in 1:3`.
- A number written before a name: `2x` → `2 * x`.
