require_relative "stage_helper"

class ElixirDnaEncodingAnalysisTest < Minitest::Test
  include ElixirAnalysis

  def test_tail_calls_get_no_comment
    assert_empty analyse("def encode(dna), do: do_encode(dna, <<>>)\ndefp do_encode([], acc), do: acc\n" \
                         "defp do_encode([n | rest], acc), do: do_encode(rest, <<acc::bitstring, n::4>>)")
  end

  def test_a_list_function
    assert_equal ["elixir.dna-encoding.use_recursion"], analyse("def encode(dna), do: Enum.map(dna, &code/1)")
  end

  def test_recursion_without_a_tail_call
    assert_equal [["elixir.dna-encoding.use_tail_call_recursion",
                   { non_tail_call_recursive_functions: "`encode/1`", tail_call_recursive_functions: "none" }]],
      analyse("def encode([]), do: <<>>\ndef encode([n | rest]), do: <<n::4, encode(rest)::bitstring>>")
  end

  private
  def analyse(body) = comments("dna-encoding", "defmodule DNA do\n#{body.gsub(/^(?=.)/, '  ')}\nend\n")
end
