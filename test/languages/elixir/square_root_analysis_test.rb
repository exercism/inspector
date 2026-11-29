require_relative "stage_helper"

class ElixirSquareRootAnalysisTest < Minitest::Test
  include ElixirAnalysis

  def test_a_search_gets_no_comment
    assert_empty analyse("def calculate(n), do: search(n, 1)\n" \
                         "defp search(n, x) when x * x >= n, do: x\ndefp search(n, x), do: search(n, x + 1)")
  end

  def test_a_built_in_root
    assert_equal ["elixir.square-root.do_not_use_built_in_sqrt"], analyse("def calculate(n), do: :math.sqrt(n)")
    assert_equal ["elixir.square-root.do_not_use_built_in_sqrt"], analyse("def calculate(n), do: n ** 0.5")
  end

  private
  def analyse(body) = comments("square-root", "defmodule SquareRoot do\n#{body.gsub(/^(?=.)/, '  ')}\nend\n")
end
