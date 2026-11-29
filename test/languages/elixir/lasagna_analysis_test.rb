require_relative "stage_helper"

class ElixirLasagnaAnalysisTest < Minitest::Test
  include ElixirAnalysis

  GOOD = <<~ELIXIR.freeze
    def expected_minutes_in_oven, do: 40
    def remaining_minutes_in_oven(minutes), do: expected_minutes_in_oven() - minutes
    def preparation_time_in_minutes(layers), do: layers * 2
    def total_time_in_minutes(layers, minutes), do: preparation_time_in_minutes(layers) + minutes
  ELIXIR

  def test_reuse_gets_no_comment
    assert_empty analyse(GOOD)
  end

  def test_no_reuse
    assert_equal ["elixir.lasagna.function_reuse"], analyse(GOOD.sub("expected_minutes_in_oven() - minutes", "40 - minutes"))
    assert_equal ["elixir.lasagna.function_reuse"], analyse(GOOD.sub("preparation_time_in_minutes(layers) +", "layers * 2 +"))
  end

  private
  def analyse(body) = comments("lasagna", "defmodule Lasagna do\n#{body.gsub(/^(?=.)/, '  ')}\nend\n")
end
