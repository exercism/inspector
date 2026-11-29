require_relative "stage_helper"

class CrystalCollatzConjectureAnalysisTest < Minitest::Test
  include CrystalAnalysis

  def test_modulo
    assert_equal ["crystal.collatz-conjecture.modulo"], analyse("number % 2 == 0 ? number // 2 : 3 * number + 1")
  end

  def test_even
    assert_empty analyse("number.even? ? number // 2 : 3 * number + 1")
  end

  private
  def analyse(body) = comments("collatz-conjecture", "module CollatzConjecture\n  def self.step(number)\n    #{body}\n  end\nend\n")
end
