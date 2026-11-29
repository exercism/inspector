require_relative "stage_helper"

class ElixirNameBadgeAnalysisTest < Minitest::Test
  include ElixirAnalysis

  def test_if_gets_no_comment
    assert_empty analyse("def print(id, name), do: if(id, do: \"[\#{id}] - \#{name}\", else: name)")
  end

  def test_no_if
    assert_equal ["elixir.name-badge.use_if"], analyse("def print(nil, name), do: name")
  end

  private
  def analyse(body) = comments("name-badge", "defmodule NameBadge do\n#{body.gsub(/^(?=.)/, '  ')}\nend\n")
end
