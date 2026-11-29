require_relative "stage_helper"

class CrystalNavigationComputerAnalysisTest < Minitest::Test
  include CrystalAnalysis

  def test_converting_a_literal
    assert_equal ["crystal.navigation-computer.to_i"], analyse("NEPTUNE_DISTANCE = 4_400_000_000.to_i64")
    assert_equal ["crystal.navigation-computer.to_i"], analyse("MARS_DISTANCE = 227_940_000.to_i")
  end

  def test_a_suffix_or_a_converted_variable
    assert_empty analyse("NEPTUNE_DISTANCE = 4_400_000_000_i64\n\ndef correct_area_analysis(measurement)\n  measurement.to_u32\nend")
  end

  private
  def analyse(body) = comments("navigation-computer", "class Navigation\n#{body}\nend\n")
end
