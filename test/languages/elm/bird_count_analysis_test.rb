require_relative "stage_helper"

class ElmBirdCountAnalysisTest < Minitest::Test
  include ElmAnalysis

  def slug = "bird-count"

  def test_a_list_function
    assert_equal ["elm.bird-count.do_not_use_list"], analyse("total counts =\n    List.sum counts")
    assert_empty analyse("total counts =\n    case counts of\n        [] -> 0\n        x :: xs -> x + total xs")
  end

  def test_an_aliased_or_exposed_list_function
    assert_equal ["elm.bird-count.do_not_use_list"], analyse("import List as L\n\ntotal counts =\n    L.sum counts")
    assert_equal ["elm.bird-count.do_not_use_list"], analyse("import List exposing (sum)\n\ntotal counts =\n    sum counts")
  end
end
