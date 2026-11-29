require_relative "stage_helper"

class CrystalGigasecondAnalysisTest < Minitest::Test
  include CrystalAnalysis

  def test_ten_to_the_power_of_nine
    assert_equal [["crystal.gigasecond.pow", { value: "10 ** 9" }]], analyse("time + (10 ** 9).seconds")
  end

  def test_another_power_or_a_literal
    assert_empty analyse("time + 1e9.seconds")
    assert_empty analyse("time + (2 ** 3).seconds")
  end

  private
  def analyse(body) = comments("gigasecond", "module Gigasecond\n  def self.from(time)\n    #{body}\n  end\nend\n")
end
