require_relative "stage_helper"

class ElixirLeapAnalysisTest < Minitest::Test
  include ElixirAnalysis

  def test_the_rule_gets_no_comment
    assert_empty analyse("def leap_year?(year), do: rem(year, 4) == 0 and (rem(year, 100) != 0 or rem(year, 400) == 0)")
  end

  def test_the_erlang_calendar
    assert_equal ["elixir.leap.erlang_calendar"], analyse("def leap_year?(year), do: :calendar.is_leap_year(year)")
  end

  private
  def analyse(body) = comments("leap", "defmodule Year do\n#{body.gsub(/^(?=.)/, '  ')}\nend\n")
end
