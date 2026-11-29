require_relative "stage_helper"

class ElixirTwoFerAnalysisTest < Minitest::Test
  include ElixirAnalysis

  INTERPOLATION = "\"One for \#{name}, one for me.\"".freeze

  GOOD = <<~ELIXIR.freeze
    @moduledoc "Shares things."
    @spec two_fer(String.t()) :: String.t()
    def two_fer(name \\\\ "you") when is_binary(name), do: "One for \#{name}, one for me."
  ELIXIR

  def test_the_expected_solution_gets_no_comment
    assert_empty analyse(GOOD)
  end

  def test_no_spec
    assert_equal ["elixir.solution.use_specification"], analyse(GOOD.sub(/@spec.*\n/, ""))
  end

  def test_no_default
    assert_equal ["elixir.two-fer.use_default_param"],
      analyse("#{GOOD.sub(' \\\\ "you"', '')}def two_fer, do: \"One for you, one for me.\"")
  end

  def test_no_guard
    assert_equal ["elixir.two-fer.use_guards"], analyse(GOOD.sub(" when is_binary(name)", ""))
  end

  def test_no_interpolation
    assert_equal ["elixir.two-fer.use_string_interpolation"],
      analyse(GOOD.sub(INTERPOLATION, '"One for " <> name <> ", one for me."'))
  end

  def test_no_moduledoc
    assert_equal ["elixir.solution.use_module_doc"], analyse(GOOD.sub(/@moduledoc.*\n/, ""))
  end

  def test_an_unneeded_header
    assert_equal ["elixir.two-fer.use_of_function_header"],
      analyse(GOOD.sub('def two_fer(name \\\\ "you")', "def two_fer(name \\\\\\\\ \"you\")\ndef two_fer(name)"))
  end

  def test_a_helper_function
    assert_equal ["elixir.two-fer.use_of_aux_functions"],
      analyse("#{GOOD.sub(INTERPOLATION, 'greet(name)')}defp greet(name), do: #{INTERPOLATION}")
  end

  private
  def analyse(body) = comments("two-fer", "defmodule TwoFer do\n#{body.gsub(/^(?=.)/, '  ')}\nend\n")
end
