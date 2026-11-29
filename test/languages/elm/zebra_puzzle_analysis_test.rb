require_relative "stage_helper"

class ElmZebraPuzzleAnalysisTest < Minitest::Test
  include ElmAnalysis

  def slug = "zebra-puzzle"

  def test_a_hardcoded_answer
    assert_equal ["elm.zebra-puzzle.do_not_hardcode_solution"],
analyse("drinksWater : Maybe Nationality\ndrinksWater =\n    Just Norwegian")
    assert_equal ["elm.zebra-puzzle.do_not_hardcode_solution"], analyse("ownsZebra =\n    Just Japanese")
    assert_empty analyse("ownsZebra =\n    Just (owner Zebra solution)")
    assert_empty analyse("ownsZebra =\n    solve |> Maybe.map .zebra")
  end
end
