require_relative "stage_helper"

class CrystalWellingtonsWeatherStationAnalysisTest < Minitest::Test
  include CrystalAnalysis

  def test_an_if_in_number_missing_sensors
    assert_equal ["crystal.wellingtons-weather-station.do_not_use_if_statement"],
      analyse("if sensors % 4 == 0\n  0\nelse\n  4 - sensors % 4\nend")
  end

  def test_one_expression
    assert_empty analyse("(4 - sensors % 4) % 4")
  end

  def test_an_if_in_another_method
    assert_empty comments("wellingtons-weather-station",
                          "class Temperature\n  def round(celsius)\n    if celsius\n      1\n    end\n  end\nend\n")
  end

  private
  def analyse(body)
    comments("wellingtons-weather-station", "class Temperature\n  def number_missing_sensors(sensors)\n#{body}\n  end\nend\n")
  end
end
