# docs/analysis.md defines the helpers in this file.
module Rosetta::Languages::Crystal::Analysis
  class ArysAmazingLasagna < Common
    guard_reuse! "preparation_time_in_minutes", in: "total_time_in_minutes",
                 item_1: "Lasagna.total_time_in_minutes", item_2: "Lasagna.preparation_time_in_minutes"
    guard_reuse! "EXPECTED_MINUTES_IN_OVEN", in: "remaining_minutes_in_oven",
                 item_1: "Lasagna.remaining_minutes_in_oven", item_2: "Lasagna::EXPECTED_MINUTES_IN_OVEN"
  end
end
