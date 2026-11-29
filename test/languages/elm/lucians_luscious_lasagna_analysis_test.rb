require_relative "stage_helper"

class ElmLuciansLusciousLasagnaAnalysisTest < Minitest::Test
  include ElmAnalysis

  def slug = "lucians-luscious-lasagna"

  def test_elapsed_time_without_preparation_time
    assert_equal ["elm.lucians-luscious-lasagna.reuse_functions"],
      analyse("elapsedTimeInMinutes layers minutes =\n    2 * layers + minutes")
    assert_empty analyse("elapsedTimeInMinutes layers minutes =\n    preparationTimeInMinutes layers + minutes")
  end
end
