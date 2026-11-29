require_relative "stage_helper"

class ElixirChessboardAnalysisTest < Minitest::Test
  include ElixirAnalysis

  GOOD = <<~ELIXIR.freeze
    def rank_range, do: 1..8
    def file_range, do: ?A..?H
    def ranks, do: Enum.to_list(rank_range())
    def files, do: Enum.map(file_range(), &<<&1>>)
  ELIXIR

  def test_the_expected_solution_gets_no_comment
    assert_empty analyse(GOOD)
  end

  def test_ranks_without_rank_range
    assert_equal ["elixir.chessboard.function_reuse"], analyse(GOOD.sub("Enum.to_list(rank_range())", "Enum.to_list(1..8)"))
  end

  def test_files_without_file_range
    assert_equal ["elixir.chessboard.function_reuse"], analyse(GOOD.sub("file_range(), &", "?A..?H, &"))
  end

  def test_a_charlist_in_place_of_a_bitstring
    assert_equal ["elixir.chessboard.change_codepoint_to_string_directly"],
      analyse(GOOD.sub("&<<&1>>", "&to_string([&1])"))
  end

  private
  def analyse(body) = comments("chessboard", "defmodule Chessboard do\n#{body.gsub(/^(?=.)/, '  ')}\nend\n")
end
