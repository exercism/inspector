require_relative "stage_helper"

class ElixirLibraryFeesAnalysisTest < Minitest::Test
  include ElixirAnalysis

  GOOD = <<~ELIXIR.freeze
    def calculate_late_fee(checkout, return, rate) do
      planned = checkout |> datetime_from_string() |> return_date()
      actual = datetime_from_string(return)
      fee = days_late(planned, actual) * rate
      if monday?(actual), do: floor(fee * 0.5), else: fee
    end
  ELIXIR

  def test_reuse_gets_no_comment
    assert_empty analyse(GOOD)
  end

  def test_no_reuse
    assert_equal ["elixir.library-fees.function_reuse"], analyse(GOOD.sub("monday?(actual)", "Date.day_of_week(actual) == 1"))
  end

  private
  def analyse(body) = comments("library-fees", "defmodule LibraryFees do\n#{body.gsub(/^(?=.)/, '  ')}\nend\n")
end
