# How Rosetta differs from the original Elixir representer

These are the Elixir-specific changes:

- **A library function with the same name as a variable or function in the solution now gets that name's placeholder.** Rosetta renames every name the solution defines wherever it appears. The original representer kept the library function's name. For example, in the golden hamming solutions, `count = ... |> Enum.count(...)` and `distance = ... |> Enum.count(...)` used to generate the same representation, and now get different ones, because the first one writes `Enum.count` with the placeholder for `count`. Rosetta uses one rule for names in every language, and a split like this only means a mentor sees one more solution.
- **The name after `as:` in an `alias` keeps its name.** Rosetta drops every `alias`, so the solution never defines the name. The original representer renamed it. For example, in `alias Foo.Bar, as: B` followed by `B.g()`, the original representer replaced `B` with a placeholder. Now `B` stays.
- **A type with parameters and a `@callback` keep their names**, because only a type without parameters counts as a definition. The original representer renamed both. For example, in `@type t(a) :: [a]` and `@callback f(x) :: y`, the original representer replaced `t` and `f` with placeholders. Now they stay. `t` in `@type t :: integer` still gets a placeholder. No golden solution has a parametrised type, and each `@callback` in the golden data is implemented with a `def`, which renames it anyway.
- **An attribute keeps its name unless the solution reads it.** This means Elixir's own attributes, such as `@impl`, `@behaviour` and `@enforce_keys`, keep their names. The original representer kept a list of Elixir's attributes, and renamed every other one. For example, in `@limit 3` followed by `def f, do: @limit`, `limit` gets a placeholder. In `@mydoc false`, which nothing reads, `mydoc` now keeps its name.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

Elixir's parser reads each of these pairs as the same program, so Rosetta gives them one representation.

- Quote style: a heredoc holding `a` and `b` on two lines → `"a\nb\n"`, and `:"abc"` → `:abc`.
- An escape and the character it stands for: `"a\sb"` → `"a b"`.
- A character and its code: `?a` → `97`.
- An empty charlist and an empty list: `''` → `[]`.
- Number syntax: `1_000` → `1000`, `0x1F` → `31`, `0b11` → `3`, `0o17` → `15`, `1.50` → `1.5` and `1.0e3` → `1000.0`.
- Brackets that only group: `(x * y) + 1` → `x * y + 1`.
- Brackets around a call's arguments: `String.upcase(x)` → `String.upcase x`, and `Mod.g()` → `Mod.g`.
- Empty brackets after a pipe: `x |> g` → `x |> g()`.
- Empty brackets after a type in `@spec` and `@type`: `integer()` → `integer`.
- A trailing comma after the last item: `[1, 2,]` → `[1, 2]`.
- A `;` between statements: `a = 1; a + x` → `a = 1` and `a + x` on two lines.
- The `do:` keyword and a `do` block: `def f(x), do: x + 1` → `def f(x) do x + 1 end`, and `if x, do: 1, else: 2` → `if x do 1 else 2 end`.
- Keyword lists and map keys: `[a: 1]` → `[{:a, 1}]`, `%{a: 1}` → `%{:a => 1}`, and `g(x, a: 1)` → `g(x, [a: 1])`.
