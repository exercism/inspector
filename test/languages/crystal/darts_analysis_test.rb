require_relative "stage_helper"

class CrystalDartsAnalysisTest < Minitest::Test
  include CrystalAnalysis

  def test_hypot
    assert_equal ["crystal.darts.uses_hypot"], analyse("distance = Math.hypot(x, y)\ndistance <= 1 ? 10 : 0")
  end

  def test_squares
    assert_equal ["crystal.darts.hypot"], analyse("distance = x ** 2 + y ** 2\ndistance <= 1 ? 10 : 0")
    assert_equal ["crystal.darts.hypot"], analyse("distance = Math.sqrt(x * x + y * y)\ndistance <= 1 ? 10 : 0")
  end

  private
  def analyse(body) = comments("darts", "module Darts\n  def self.score(x, y)\n#{body}\n  end\nend\n")
end
