require_relative "stage_helper"

class ElixirListOpsAnalysisTest < Minitest::Test
  include ElixirAnalysis

  def test_recursion_gets_no_comment
    assert_empty analyse("def count([]), do: 0\ndef count([_ | tail]), do: 1 + count(tail)")
  end

  def test_a_list_function
    assert_equal ["elixir.list-ops.do_not_use_list_functions"], analyse("def append(a, b), do: a ++ b")
    assert_equal ["elixir.list-ops.do_not_use_list_functions"], analyse("def count(list), do: length(list)")
  end

  private
  def analyse(body) = comments("list-ops", "defmodule ListOps do\n#{body.gsub(/^(?=.)/, '  ')}\nend\n")
end
