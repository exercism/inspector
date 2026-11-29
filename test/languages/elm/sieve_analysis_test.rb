require_relative "stage_helper"

class ElmSieveAnalysisTest < Minitest::Test
  include ElmAnalysis

  KEY = "elm.sieve.do_not_use_division_or_modulo".freeze

  def slug = "sieve"

  def test_division_or_modulo
    assert_equal [KEY], analyse("isMultiple a b =\n    modBy a b == 0")
    assert_equal [KEY], analyse("isMultiple a b =\n    remainderBy a b == 0")
    assert_equal [KEY], analyse("isMultiple a b =\n    (b // a) * a == b")
    assert_equal [KEY], analyse("half a =\n    List.map ((/) 2) a")
  end

  def test_crossing_out_multiples
    assert_empty analyse("multiples limit p =\n    List.range 2 limit |> List.map ((*) p)")
  end
end
