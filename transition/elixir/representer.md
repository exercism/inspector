Rosetta replaces `exercism/elixir-representer` for Elixir.
[The README](../README.md#representer) lists the differences that apply to every language.

- A library function with the same name as a variable or function in the solution now gets that name's placeholder.
- The name after `as:` in an `alias` keeps its name.
- A type with parameters and a `@callback` keep their names.
- An attribute keeps its name unless the solution reads it.

## Solutions that no longer share a representation

- Rosetta renames every name the solution defines wherever it appears, so a library function with the same name as one of the solution's variables or functions gets the same placeholder. The old representer kept the library function's name.
  In the golden hamming solutions, `count = ... |> Enum.count(...)` and `distance = ... |> Enum.count(...)` were one representation. Now they're two, because the first one writes `Enum.count` with the placeholder for `count`.

## Other changes

- The name given with `as:` keeps its name, because Rosetta drops every `alias`, so the solution never defines it. The old representer renamed it.
  In `alias Foo.Bar, as: B` followed by `B.g()`, the old representer replaced `B` with a placeholder. Now `B` stays.
- A type with parameters and a `@callback` keep their names, because only a type without parameters counts as a definition. The old representer renamed both.
  In `@type t(a) :: [a]` and `@callback f(x) :: y`, the old representer replaced `t` and `f` with placeholders. Now they stay. `t` in `@type t :: integer` still gets a placeholder.
- An attribute counts as defined only if the solution reads it, so Elixir's own attributes, such as `@impl`, `@behaviour` and `@enforce_keys`, keep their names. The old representer kept a list of Elixir's attributes, and renamed every other one.
  In `@limit 3` followed by `def f, do: @limit`, `limit` gets a placeholder. In `@mydoc false`, which nothing reads, `mydoc` now keeps its name.

## Spellings that share a representation

Elixir's parser reads each of these pairs as the same program, so Rosetta gives them one representation.

- Quote style: a heredoc holding `a` and `b` on two lines → `"a\nb\n"`, and `:"abc"` → `:abc`.
- An escape and the character it stands for: `"a\sb"` → `"a b"`.
- A character and its code: `?a` → `97`.
- An empty charlist and an empty list: `''` → `[]`.
- Number spelling: `1_000` → `1000`, `0x1F` → `31`, `0b11` → `3`, `0o17` → `15`, `1.50` → `1.5` and `1.0e3` → `1000.0`.
- Brackets that only group: `(x * y) + 1` → `x * y + 1`.
- Brackets around a call's arguments: `String.upcase(x)` → `String.upcase x`, and `Mod.g()` → `Mod.g`.
- Empty brackets after a pipe: `x |> g` → `x |> g()`.
- Empty brackets after a type in `@spec` and `@type`: `integer()` → `integer`.
- A trailing comma after the last item: `[1, 2,]` → `[1, 2]`.
- A `;` between statements: `a = 1; a + x` → `a = 1` and `a + x` on two lines.
- The `do:` keyword and a `do` block: `def f(x), do: x + 1` → `def f(x) do x + 1 end`, and `if x, do: 1, else: 2` → `if x do 1 else 2 end`.
- Keyword lists and map keys: `[a: 1]` → `[{:a, 1}]`, `%{a: 1}` → `%{:a => 1}`, and `g(x, a: 1)` → `g(x, [a: 1])`.
