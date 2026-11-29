require_relative "stage_helper"

class ElixirHighSchoolSweetheartAnalysisTest < Minitest::Test
  include ElixirAnalysis

  GOOD = <<~ELIXIR.freeze
    def first_letter(name), do: name |> String.trim() |> String.first()
    def initial(name), do: "\#{name |> first_letter() |> String.upcase()}."
    def initials(full_name), do: full_name |> String.split() |> Enum.map_join(" ", &initial/1)
    def pair(a, b) do
      \"\"\"
      \#{initials(a)} + \#{initials(b)}
      \"\"\"
    end
  ELIXIR

  def test_the_expected_solution_gets_no_comment
    assert_empty analyse(GOOD)
  end

  def test_initials_without_initial
    assert_equal ["elixir.high-school-sweetheart.function_reuse"], analyse(GOOD.sub("&initial/1", "&String.first/1"))
  end

  def test_no_multiline_string
    assert_equal ["elixir.high-school-sweetheart.multiline_string"],
      analyse(GOOD.sub(/  """\n.*\n  """/, "  \"\#{initials(a)} + \#{initials(b)}\""))
  end

  private
  def analyse(body) = comments("high-school-sweetheart", "defmodule HighSchoolSweetheart do\n#{body.gsub(/^(?=.)/, '  ')}\nend\n")
end
