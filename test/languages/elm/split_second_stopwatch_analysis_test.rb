require_relative "stage_helper"

class ElmSplitSecondStopwatchAnalysisTest < Minitest::Test
  include ElmAnalysis

  def slug = "split-second-stopwatch"

  def test_a_type_alias
    assert_equal ["elm.split-second-stopwatch.no_stopwatch_type_alias"], analyse("type alias Stopwatch =\n    { laps : List Int }")
    assert_empty analyse("type Stopwatch\n    = Stopwatch { laps : List Int }")
  end

  def test_exposing_the_constructors
    key = "elm.split-second-stopwatch.no_stopwatch_export_all"
    code = "type Stopwatch\n    = Stopwatch { laps : List Int }\n"
    assert_equal [key], comments(slug, "module SplitSecondStopwatch exposing (Stopwatch(..), new)\n\n#{code}")
    assert_empty comments(slug, "module SplitSecondStopwatch exposing (Stopwatch, new)\n\n#{code}")
    assert_empty comments(slug, "module SplitSecondStopwatch exposing (..)\n\n#{code}")
  end
end
