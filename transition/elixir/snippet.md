Rosetta replaces `exercism/snippet-extractor` for Elixir.
[The README](../README.md#snippet) lists the differences that apply to every language.

- The snippet leaves out every `@moduledoc`, `@doc` and `@typedoc`, however it is written, including `@doc false`, `@moduledoc false` and `@doc("...")`. Snippet-extractor only left out a docstring written in one of the quote styles listed in its rules.
  For this file, the snippet kept `@moduledoc false`, `@doc false` and `@doc("Paren")`. Now it leaves them out:
  ```elixir
  defmodule Leap do
    @moduledoc false

    @spec leap_year?(integer) :: boolean
    def leap_year?(year) do
      rem(year, 4) == 0
    end

    @doc false
    def helper, do: "# not a comment"
    @doc("Paren")
    def x, do: 1
  end
  ```
