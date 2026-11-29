require_relative "stage_helper"

class CrystalCrystalHunterAnalysisTest < Minitest::Test
  include CrystalAnalysis

  def test_comparing_to_a_boolean
    assert_equal ["crystal.crystal-hunter.true_false"], analyse("power_up_active == true")
    assert_equal ["crystal.crystal-hunter.true_false"], analyse("false == touching_bandit")
  end

  def test_using_the_boolean
    assert_empty analyse("!touching_bandit && power_up_active")
  end

  private
  def analyse(body)
    comments("crystal-hunter", "class Rules\n  def bonus_points?(power_up_active, touching_bandit)\n    #{body}\n  end\nend\n")
  end
end
