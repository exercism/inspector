require_relative "stage_helper"

class ElmStrainAnalysisTest < Minitest::Test
  include ElmAnalysis

  def slug = "strain"

  def test_a_filter_function
    assert_equal ["elm.strain.do_not_use_filter"], analyse("keep predicate list =\n    List.filter predicate list")
    assert_equal ["elm.strain.do_not_use_filter"], analyse("keep predicate list =\n    List.filterMap predicate list")
    assert_empty analyse("keep predicate list =\n    List.foldr (\\x acc -> if predicate x then x :: acc else acc) [] list")
  end
end
