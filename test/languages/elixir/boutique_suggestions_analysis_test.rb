require_relative "stage_helper"

class ElixirBoutiqueSuggestionsAnalysisTest < Minitest::Test
  include ElixirAnalysis

  def test_a_comprehension_gets_no_comment
    assert_empty analyse("def get_combinations(tops, bottoms), do: for(top <- tops, bottom <- bottoms, do: {top, bottom})")
  end

  def test_no_comprehension
    assert_equal ["elixir.boutique-suggestions.use_list_comprehensions"],
      analyse("def get_combinations(tops, bottoms), do: tops |> zip(bottoms)")
  end

  def test_an_enum_function
    assert_equal ["elixir.boutique-suggestions.use_list_comprehensions"],
      analyse("def get_combinations(tops, bottoms), do: Enum.zip(for(top <- tops, do: top), bottoms)")
  end

  private
  def analyse(body) = comments("boutique-suggestions", "defmodule BoutiqueSuggestions do\n#{body.gsub(/^(?=.)/, '  ')}\nend\n")
end
