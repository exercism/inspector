require_relative "stage_helper"

class ElmKurokosClockAnalysisTest < Minitest::Test
  include ElmAnalysis

  def slug = "kurokos-clock"

  def test_show_date_time_without_its_helpers
    assert_equal ["elm.kurokos-clock.use_showLocalDate_and_showLocalTime"],
      analyse("showDateTime locale posix =\n    showLocalDate locale 1 2 3")
    assert_empty analyse("showDateTime locale posix =\n    showLocalDate locale 1 2 3 ++ \" \" ++ showLocalTime locale 4 5")
  end
end
