require_relative "stage_helper"

class ElixirAccumulateAnalysisTest < Minitest::Test
  include ElixirAnalysis

  def test_recursion_gets_no_comment
    assert_empty analyse("def accumulate([], _), do: []\ndef accumulate([head | tail], fun), do: [fun.(head) | accumulate(tail, fun)]")
  end

  def test_a_list_function
    assert_equal ["elixir.accumulate.use_recursion"], analyse("def accumulate(list, fun), do: Enum.map(list, fun)")
  end

  private
  def analyse(body) = comments("accumulate", "defmodule Accumulate do\n#{body.gsub(/^(?=.)/, '  ')}\nend\n")
end
