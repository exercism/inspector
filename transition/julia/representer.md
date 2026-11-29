# How Rosetta differs from the original Julia representer

Julia had no representer of its own, so the track used Basic. These are the Julia-specific changes from Basic:

- **Line breaks and indentation make no difference.** Basic kept each line and the width of its indentation. For example, `f(x) =` with `x` on the next line and `f(x) = x` used to get different representations, and now generate the same representation. Julia's parser reads both as the same function.
- **`for i in xs`, `for i = xs` and `for i ∈ xs` are the same.** For example, `for i = 1:3` and `for i in 1:3`, with the same body, now generate the same representation, and `for i ∈ 1:3` joins them. Julia reads all three as the same loop.
- **A number written before a name is the same as the multiplication.** For example, `y = 2x` and `y = 2 * x` now generate the same representation. Julia reads `2x` as `2 * x`.
- **`include("file.jl")` makes no difference**, as an import doesn't. Basic dropped only the lines that start with `using` or `import`. For example, `include("helper.jl")` followed by `f(x) = x` and `f(x) = x` on its own now generate the same representation.
- **Every Julia file the student submits counts.** Basic only read the files listed in `files.solution` in the exercise's `.meta/config.json`. For example, two cater-waiter solutions with the same `cater-waiter.jl`, one of which also submitted the exercise's `sets_categories_data.jl`, used to generate the same representation, and now get different ones. Rosetta reads every source file the student submits, because any of them can hold code the solution uses.
- **A docstring's text counts, down to a space on one of its blank lines**, because a docstring is a string. For example, two nucleotide-count solutions with the same code, one of which has a space on a blank line of its docstring, used to generate the same representation, and now get different ones. [suggestions.md](./suggestions.md) proposes dropping docstrings, which would give these two one representation again.
- **A function that the solution adds a method to after `import Base: show` counts as defined by the solution**, so it gets a placeholder. A method added with `Base.isless(a, b) = ...` keeps its name. For example, in `import Base: show` and `show(io::IO, c::Clock) = print(io, c.h)`, `show` gets a placeholder. Rosetta reads `show(io::IO, c::Clock) = ...` as a definition, and renames every name the solution defines.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

Julia's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic gave each pair two representations.

- Quote style: `"""you"""` → `"you"`. A triple-quoted string that spans lines keeps its text as written, because Julia removes its indentation.
- An escape and the character it stands for: `"\u41"` → `"A"`, and `'\u41'` → `'A'`. A character stays apart from a string with the same text, and prefixed strings, such as `r"a"` and `raw"a"`, keep their text.
- Brackets around an interpolated name: `"a$(b)"` → `"a$b"`.
- Number syntax: `1_000` → `1000`, `1.50` → `1.5`, `1.` → `1.0` and `1e3` → `1000.0`. Hexadecimal, octal and binary integers and `Float32`s keep their text, because the way they're written sets their type, so `0x1F` and `31` stay apart.
- Brackets that only group: `(a * b) + c` → `a * b + c`.
- A trailing comma after the last item: `[1, 2,]` → `[1, 2]`, `(1, 2,)` → `(1, 2)` and `f(a, b,)` → `f(a, b)`.
- A `;` at the end of a statement: `a = 1;` → `a = 1`. The `;` before keyword arguments and the `;` in a matrix stay.
- The operator of a loop binding: `for i = 1:3` → `for i in 1:3`, and `for i ∈ 1:3` → `for i in 1:3`.
- A number written before a name: `2x` → `2 * x`.
