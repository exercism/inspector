require_relative "stage_helper"

class ElixirStrainAnalysisTest < Minitest::Test
  include ElixirAnalysis

  def test_recursion_gets_no_comment
    assert_empty analyse("def keep([], _), do: []\n" \
                         "def keep([h | t], fun), do: if(fun.(h), do: [h | keep(t, fun)], else: keep(t, fun))")
  end

  def test_filter
    assert_equal ["elixir.strain.use_recursion"], analyse("def keep(list, fun), do: Enum.filter(list, fun)")
  end

  private
  def analyse(body) = comments("strain", "defmodule Strain do\n#{body.gsub(/^(?=.)/, '  ')}\nend\n")
end
