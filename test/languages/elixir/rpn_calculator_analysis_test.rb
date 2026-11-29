require_relative "stage_helper"

class ElixirRpnCalculatorAnalysisTest < Minitest::Test
  include ElixirAnalysis

  def test_rescue_gets_no_comment
    assert_empty comments("rpn-calculator", <<~ELIXIR)
      defmodule RPNCalculator do
        def calculate_verbose(stack, op) do
          {:ok, op.(stack)}
        rescue
          e -> {:error, e.message}
        end
      end
    ELIXIR
  end
end
