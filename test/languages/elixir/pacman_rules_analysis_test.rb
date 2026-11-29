require_relative "stage_helper"

class ElixirPacmanRulesAnalysisTest < Minitest::Test
  include ElixirAnalysis

  def test_boolean_operators_get_no_comment
    assert_empty analyse("def eat_ghost?(power, touching), do: power and touching")
  end

  def test_relaxed_operators
    assert_equal ["elixir.pacman-rules.use_strictly_boolean_operators"],
      analyse("def eat_ghost?(power, touching), do: power && touching")
    assert_equal ["elixir.pacman-rules.use_strictly_boolean_operators"], analyse("def lose?(power, touching), do: !power")
  end

  private
  def analyse(body) = comments("pacman-rules", "defmodule Rules do\n#{body.gsub(/^(?=.)/, '  ')}\nend\n")
end
