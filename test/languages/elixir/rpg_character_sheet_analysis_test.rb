require_relative "stage_helper"

class ElixirRpgCharacterSheetAnalysisTest < Minitest::Test
  include ElixirAnalysis

  GOOD = <<~ELIXIR.freeze
    def welcome, do: IO.puts("Welcome!")
    def run do
      welcome()
      %{name: ask_name(), class: ask_class(), level: ask_level()}
      |> IO.inspect(label: "Your character")
    end
  ELIXIR

  def test_the_expected_solution_gets_no_comment
    assert_empty analyse(GOOD)
  end

  def test_welcome_ending_with_ok
    assert_equal ["elixir.rpg-character-sheet.welcome_ends_with_IO_puts"],
      analyse(GOOD.sub('def welcome, do: IO.puts("Welcome!")', "def welcome do\n  IO.puts(\"Welcome!\")\n  :ok\nend"))
  end

  def test_no_reuse
    assert_equal ["elixir.rpg-character-sheet.run_uses_other_functions"], analyse(GOOD.sub("  welcome()\n", ""))
  end

  def test_inspect_without_a_label
    assert_equal ["elixir.rpg-character-sheet.IO_inspect_uses_label"],
      analyse(GOOD.sub('IO.inspect(label: "Your character")', "IO.inspect()"))
  end

  private
  def analyse(body) = comments("rpg-character-sheet", "defmodule RPG.CharacterSheet do\n#{body.gsub(/^(?=.)/, '  ')}\nend\n")
end
