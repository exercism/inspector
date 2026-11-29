require_relative "stage_helper"

class ElixirCommunityGardenAnalysisTest < Minitest::Test
  include ElixirAnalysis

  def test_get_and_update_gets_no_comment
    assert_empty analyse("def register(pid, name), do: Agent.get_and_update(pid, &add(&1, name))")
  end

  def test_register_without_get_and_update
    assert_equal ["elixir.community-garden.use_get_and_update"],
      analyse("def register(pid, name) do\n  Agent.update(pid, &add(&1, name))\n  Agent.get(pid, &hd/1)\nend")
  end

  private
  def analyse(body) = comments("community-garden", "defmodule CommunityGarden do\n#{body.gsub(/^(?=.)/, '  ')}\nend\n")
end
