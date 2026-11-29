require_relative "stage_helper"

class CrystalLeapAnalysisTest < Minitest::Test
  include CrystalAnalysis

  def test_divisible_by_with_no_conditional
    assert_empty analyse("year.divisible_by?(4) && (!year.divisible_by?(100) || year.divisible_by?(400))")
  end

  def test_an_if
    assert_equal ["crystal.leap.do_not_use_if_statement"],
      analyse("if year.divisible_by?(100)\n  year.divisible_by?(400)\nelse\n  year.divisible_by?(4)\nend")
    assert_equal ["crystal.leap.do_not_use_if_statement"],
      analyse("year.divisible_by?(100) ? year.divisible_by?(400) : year.divisible_by?(4)")
  end

  def test_modulo
    assert_equal ["crystal.leap.use-is-divisable_by"], analyse("year % 4 == 0 && (year % 100 != 0 || year % 400 == 0)")
  end

  private
  def analyse(body) = comments("leap", "class Year\n  def self.leap?(year)\n#{body}\n  end\nend\n")
end
