require_relative "stage_helper"

class ElixirRpnCalculatorOutputAnalysisTest < Minitest::Test
  include ElixirAnalysis

  GOOD = <<~ELIXIR.freeze
    def calculate(resource, equation) do
      {:ok, file} = resource.open()
      try do
        IO.write(file, equation)
      rescue
        _ -> {:error, "Writing to output resource failed"}
      else
        _ -> {:ok, equation}
      after
        resource.close(file)
      end
    end
  ELIXIR

  def test_try_with_every_block_gets_no_comment
    assert_empty analyse(GOOD)
  end

  def test_try_without_after
    assert_equal ["elixir.rpn-calculator-output.try_rescue_else_after"], analyse(GOOD.sub(/  after\n.*\n/, ""))
  end

  private
  def analyse(body) = comments("rpn-calculator-output", "defmodule RPNCalculator.Output do\n#{body.gsub(/^(?=.)/, '  ')}\nend\n")
end
