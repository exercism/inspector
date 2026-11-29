require_relative "stage_helper"

class ElmListOpsAnalysisTest < Minitest::Test
  include ElmAnalysis

  def slug = "list-ops"

  def test_a_list_function
    assert_equal ["elm.list-ops.do_not_use_list"], analyse("length list =\n    List.length list")
    assert_empty analyse("length list =\n    foldl (\\_ n -> n + 1) 0 list")
  end
end
