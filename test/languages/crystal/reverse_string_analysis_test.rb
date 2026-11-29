require_relative "stage_helper"

class CrystalReverseStringAnalysisTest < Minitest::Test
  include CrystalAnalysis

  def test_reverse
    assert_equal ["crystal.reverse-string.reverse"], analyse("input.reverse")
  end

  def test_building_the_string
    assert_empty analyse("input.chars.reduce(\"\") { |reversed, char| char + reversed }")
  end

  private
  def analyse(body) = comments("reverse-string", "module ReverseString\n  def self.reverse(input)\n    #{body}\n  end\nend\n")
end
