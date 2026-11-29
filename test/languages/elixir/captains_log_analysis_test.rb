require_relative "stage_helper"

class ElixirCaptainsLogAnalysisTest < Minitest::Test
  include ElixirAnalysis

  GOOD = <<~ELIXIR.freeze
    def random_planet_class, do: Enum.random(@planetary_classes)
    def random_ship_registry_number, do: "NCC-\#{Enum.random(1000..9999)}"
    def random_stardate, do: 41_000.0 + :rand.uniform() * 1000
    def format_stardate(stardate), do: to_string(:io_lib.format("~.1f", [stardate]))
  ELIXIR

  def test_the_expected_solution_gets_no_comment
    assert_empty analyse(GOOD)
  end

  def test_no_enum_random
    assert_equal ["elixir.captains-log.use_enum_random"], analyse(GOOD.sub("Enum.random(1000..9999)", ":rand.uniform(9000) + 999"))
  end

  def test_enum_random_in_random_stardate
    assert_equal ["elixir.captains-log.do_not_use_enum_random"], analyse("def random_stardate, do: Enum.random(41_000..42_000)")
  end

  def test_uniform_real_in_random_stardate
    assert_equal ["elixir.captains-log.do_not_use_rand_uniform_real"],
analyse("def random_stardate, do: :rand.uniform_real() + 41_000")
  end

  def test_no_rand_uniform_in_random_stardate
    assert_equal ["elixir.captains-log.use_rand_uniform"], analyse("def random_stardate, do: 41_000.0")
    assert_equal ["elixir.solution.deprecated_random_module"], analyse("def random_stardate, do: :random.uniform() + 41_000")
  end

  def test_no_erlang_in_format_stardate
    assert_equal ["elixir.captains-log.use_erlang"], analyse("def format_stardate(stardate), do: Float.to_string(stardate)")
    assert_empty analyse("def format_stardate(stardate), do: :erlang.float_to_binary(stardate, decimals: 1)")
  end

  private
  def analyse(body) = comments("captains-log", "defmodule CaptainsLog do\n#{body.gsub(/^(?=.)/, '  ')}\nend\n")
end
