require_relative "stage_helper"

class ElmCustomSetAnalysisTest < Minitest::Test
  include ElmAnalysis

  def slug = "custom-set"

  def test_a_set_function
    assert_equal ["elm.custom-set.do_not_use_set"], analyse("fromList list =\n    Set.fromList list")
    assert_empty analyse("fromList list =\n    List.foldl insert empty list")
  end
end
