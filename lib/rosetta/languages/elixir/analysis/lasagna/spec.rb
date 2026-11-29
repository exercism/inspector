# docs/analysis.md defines the helpers in this file.
# The tests call Lasagna.expected_minutes_in_oven, remaining_minutes_in_oven,
# preparation_time_in_minutes, total_time_in_minutes and alarm.
module Rosetta::Languages::Elixir::Analysis
  class Lasagna < Common
    guard_calls! "expected_minutes_in_oven", in: "remaining_minutes_in_oven", comment: "elixir.lasagna.function_reuse"
    guard_calls! "preparation_time_in_minutes", in: "total_time_in_minutes", comment: "elixir.lasagna.function_reuse"
    guard_common_checks!
  end
end
