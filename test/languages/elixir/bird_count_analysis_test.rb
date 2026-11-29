require_relative "stage_helper"

class ElixirBirdCountAnalysisTest < Minitest::Test
  include ElixirAnalysis

  def test_recursion_gets_no_comment
    assert_empty analyse("def total([]), do: 0\ndef total([head | tail]), do: head + total(tail)")
  end

  def test_a_list_function
    assert_equal ["elixir.bird-count.use_recursion"], analyse("def total(list), do: Enum.sum(list)")
    assert_equal ["elixir.bird-count.use_recursion"], analyse("def total(list), do: length(for x <- list, x > 0, do: x)")
  end

  private
  def analyse(body) = comments("bird-count", "defmodule BirdCount do\n#{body.gsub(/^(?=.)/, '  ')}\nend\n")
end
