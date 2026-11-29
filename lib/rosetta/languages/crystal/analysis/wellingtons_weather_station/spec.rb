# docs/analysis.md defines the helpers in this file.
module Rosetta::Languages::Crystal::Analysis
  class WellingtonsWeatherStation < Common
    guard_avoids_conditionals! in: "number_missing_sensors",
                               comment: "crystal.wellingtons-weather-station.do_not_use_if_statement"
  end
end
