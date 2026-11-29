require_relative "stage_helper"

class ElixirGermanSysadminAnalysisTest < Minitest::Test
  include ElixirAnalysis

  GOOD = <<~ELIXIR.freeze
    def sanitize(''), do: ''
    def sanitize([head | tail]) do
      cleaned =
        case head do
          ?ä -> 'ae'
          ?_ -> '_'
          head when head >= ?a and head <= ?z -> [head]
          _ -> ''
        end
      cleaned ++ sanitize(tail)
    end
  ELIXIR

  def test_the_expected_solution_gets_no_comment
    assert_empty analyse(GOOD)
  end

  def test_a_string_function
    assert_equal ["elixir.german-sysadmin.no_string"], analyse("#{GOOD}\ndef f(x), do: String.downcase(x)")
    assert_equal ["elixir.german-sysadmin.no_string"], analyse("#{GOOD}\ndef f(x), do: <<x>>")
  end

  def test_no_case
    assert_equal ["elixir.german-sysadmin.use_case"], analyse("def sanitize(x), do: x")
  end

  def test_a_code_point_as_an_integer
    assert_equal ["elixir.solution.no_integer_literal"], analyse(GOOD.sub("?_ ->", "95 ->"))
  end

  private
  def analyse(body) = comments("german-sysadmin", "defmodule Username do\n#{body.gsub(/^(?=.)/, '  ')}\nend\n")
end
