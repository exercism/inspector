# How Rosetta differs from the original snippet extractor for Elixir

These are the Elixir-specific changes:

- **The snippet leaves out every `@moduledoc`, `@doc` and `@typedoc`, however it is written**, including `@doc false`, `@moduledoc false` and `@doc("...")`. The original snippet extractor only left out a docstring written in one of the quote styles listed in its rules. For example, the snippet for this file used to keep `@moduledoc false`, `@doc false` and `@doc("Paren")`, and now leaves them out:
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

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
