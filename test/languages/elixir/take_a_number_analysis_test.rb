require_relative "stage_helper"

class ElixirTakeANumberAnalysisTest < Minitest::Test
  include ElixirAnalysis

  def test_a_process_by_hand_gets_no_comment
    assert_empty analyse("def start, do: spawn(fn -> loop(0) end)\ndefp loop(n) do\n  receive do\n    _ -> loop(n + 1)\n  end\nend")
  end

  def test_an_agent
    assert_equal ["elixir.take-a-number.do_not_use_abstractions"], analyse("def start, do: Agent.start(fn -> 0 end)")
    assert_equal ["elixir.take-a-number.do_not_use_abstractions"], analyse("use GenServer\ndef start, do: 1")
  end

  private
  def analyse(body) = comments("take-a-number", "defmodule TakeANumber do\n#{body.gsub(/^(?=.)/, '  ')}\nend\n")
end
