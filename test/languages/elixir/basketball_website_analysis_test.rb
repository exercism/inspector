require_relative "stage_helper"

class ElixirBasketballWebsiteAnalysisTest < Minitest::Test
  include ElixirAnalysis

  GOOD = "def extract_from_path(data, path), do: path |> String.split(\".\") |> Enum.reduce(data, &(&2[&1]))\n" \
         "def get_in_path(data, path), do: get_in(data, String.split(path, \".\"))".freeze

  def test_the_expected_solution_gets_no_comment
    assert_empty analyse(GOOD)
  end

  def test_a_map_function
    assert_equal ["elixir.basketball-website.no_map"], analyse("#{GOOD}\ndef f(m), do: Map.get(m, :a)")
  end

  def test_get_in_in_extract_from_path
    assert_equal ["elixir.basketball-website.get_in"], analyse("def extract_from_path(data, path), do: get_in(data, [path])")
  end

  def test_no_get_in_in_get_in_path
    assert_equal ["elixir.basketball-website.get_in"], analyse("def get_in_path(data, path), do: data[path]")
  end

  private
  def analyse(body) = comments("basketball-website", "defmodule BasketballWebsite do\n#{body.gsub(/^(?=.)/, '  ')}\nend\n")
end
