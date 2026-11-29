require_relative "stage_helper"

class ElixirGuessingGameAnalysisTest < Minitest::Test
  include ElixirAnalysis

  GOOD = <<~ELIXIR.freeze
    def compare(secret, guess \\\\ :no_guess)
    def compare(_, :no_guess), do: "Make a guess"
    def compare(secret, secret), do: "Correct"
    def compare(secret, guess) when guess > secret, do: "Too high"
    def compare(_, _), do: "Too low"
  ELIXIR

  def test_the_expected_solution_gets_no_comment
    assert_empty analyse(GOOD)
  end

  def test_no_guards
    assert_equal ["elixir.guessing-game.use_guards"], analyse(GOOD.sub(" when guess > secret", ""))
  end

  def test_no_default_argument
    assert_equal ["elixir.guessing-game.use_default_argument"], analyse(GOOD.sub(" \\\\ :no_guess", ""))
  end

  def test_a_conditional
    assert_equal ["elixir.guessing-game.use_multiple_clause_functions"],
      analyse("#{GOOD}\ndefp f(x), do: if(x, do: 1, else: 2)")
  end

  private
  def analyse(body) = comments("guessing-game", "defmodule GuessingGame do\n#{body.gsub(/^(?=.)/, '  ')}\nend\n")
end
