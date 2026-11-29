require_relative "stage_helper"

class ElixirWineCellarAnalysisTest < Minitest::Test
  include ElixirAnalysis

  def test_get_values_gets_no_comment
    assert_empty analyse("def filter(cellar, color), do: Keyword.get_values(cellar, color)")
  end

  def test_no_get_values
    assert_equal ["elixir.wine-cellar.use_keyword_get_values"],
      analyse("def filter(cellar, color), do: for({^color, wine} <- cellar, do: wine)")
  end

  private
  def analyse(body) = comments("wine-cellar", "defmodule WineCellar do\n#{body.gsub(/^(?=.)/, '  ')}\nend\n")
end
