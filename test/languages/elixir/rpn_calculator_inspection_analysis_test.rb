require_relative "stage_helper"

class ElixirRpnCalculatorInspectionAnalysisTest < Minitest::Test
  include ElixirAnalysis

  def test_start_link_gets_no_comment
    assert_empty analyse("def start_reliability_check(calc, input), do: %{input: input, pid: spawn_link(fn -> calc.(input) end)}")
  end

  def test_linking_by_hand
    assert_equal ["elixir.rpn-calculator-inspection.use_start_link"],
      analyse("def start_reliability_check(calc, input) do\n  pid = spawn(fn -> calc.(input) end)\n  Process.link(pid)\n  pid\nend")
  end

  def test_no_start_link
    assert_equal ["elixir.rpn-calculator-inspection.use_start_link"],
      analyse("def start_reliability_check(calc, _), do: spawn(calc)")
  end

  private
  def analyse(body)
    comments("rpn-calculator-inspection", "defmodule RPNCalculatorInspection do\n#{body.gsub(/^(?=.)/, '  ')}\nend\n")
  end
end
