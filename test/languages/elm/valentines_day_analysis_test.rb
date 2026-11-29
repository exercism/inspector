require_relative "stage_helper"

class ElmValentinesDayAnalysisTest < Minitest::Test
  include ElmAnalysis

  def slug = "valentines-day"

  def test_rate_activity_without_case
    assert_equal ["elm.valentines-day.use_case_statement"],
analyse("rateActivity activity =\n    if activity == BoardGame then No else Maybe")
    assert_empty analyse("rateActivity activity =\n    case activity of\n        BoardGame -> No\n        _ -> Maybe")
  end
end
