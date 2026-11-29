require_relative "stage_helper"

class ElmMariosMarvellousLasagnaAnalysisTest < Minitest::Test
  include ElmAnalysis

  def slug = "marios-marvellous-lasagna"

  def test_remaining_time_without_let
    assert_equal ["elm.marios-marvellous-lasagna.use_let"],
      analyse("remainingTimeInMinutes layers minutes =\n    2 * layers + 40 - minutes")
    assert_empty analyse("remainingTimeInMinutes layers minutes =\n    let\n        prep = 2 * layers\n    in\n" \
                         "    prep + 40 - minutes")
  end
end
