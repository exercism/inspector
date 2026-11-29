require_relative "stage_helper"

class ElixirFreelancerRatesAnalysisTest < Minitest::Test
  include ElixirAnalysis

  GOOD = <<~ELIXIR.freeze
    def apply_discount(before, discount), do: before * (1 - discount / 100)
    def monthly_rate(rate, discount), do: ceil(apply_discount(rate * 8.0 * 22, discount))
    def days_in_budget(budget, rate, discount), do: Float.floor(budget / apply_discount(rate * 8.0, discount), 1)
  ELIXIR

  def test_reuse_gets_no_comment
    assert_empty analyse(GOOD)
  end

  def test_no_reuse
    assert_equal ["elixir.freelancer-rates.apply_discount_function_reuse"],
      analyse(GOOD.sub("apply_discount(rate * 8.0 * 22, discount)", "rate * 8.0 * 22 * (1 - discount / 100)"))
  end

  private
  def analyse(body) = comments("freelancer-rates", "defmodule FreelancerRates do\n#{body.gsub(/^(?=.)/, '  ')}\nend\n")
end
