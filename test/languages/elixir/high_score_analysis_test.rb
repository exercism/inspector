require_relative "stage_helper"

class ElixirHighScoreAnalysisTest < Minitest::Test
  include ElixirAnalysis

  GOOD = <<~ELIXIR.freeze
    @initial_score 0
    def add_player(scores, name, score \\\\ @initial_score), do: Map.put(scores, name, score)
    def reset_score(scores, name), do: add_player(scores, name)
    def update_score(scores, name, score), do: Map.update(scores, name, score, &(&1 + score))
  ELIXIR

  def test_the_expected_solution_gets_no_comment
    assert_empty analyse(GOOD)
  end

  def test_a_default_without_the_attribute
    assert_equal ["elixir.high-score.use_default_argument_with_module_attribute"],
      analyse(GOOD.sub("@initial_score)", "0)"))
  end

  def test_update_score_without_map_update
    assert_equal ["elixir.high-score.use_map_update"],
      analyse(GOOD.sub("Map.update(scores, name, score, &(&1 + score))", "Map.put(scores, name, scores[name] + score)"))
  end

  def test_no_attribute_for_the_initial_score
    assert_equal ["elixir.high-score.use_module_attribute"], analyse(GOOD.sub("@initial_score 0", "@initial_score 1"))
  end

  def test_reset_score_with_a_zero
    assert_equal ["elixir.high-score.use_module_attribute"], analyse(GOOD.sub("add_player(scores, name)", "Map.put(scores, name, 0)"))
    assert_empty analyse(GOOD.sub("add_player(scores, name)", "Map.put(scores, name, @initial_score)"))
  end

  private
  def analyse(body) = comments("high-score", "defmodule HighScore do\n#{body.gsub(/^(?=.)/, '  ')}\nend\n")
end
