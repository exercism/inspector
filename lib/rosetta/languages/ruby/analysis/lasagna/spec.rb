# docs/analysis.md defines the helpers in this file.
# The tests call Lasagna#remaining_minutes_in_oven,
# #preparation_time_in_minutes and #total_time_in_minutes.
module Rosetta::Languages::Ruby::Analysis
  class Lasagna < Common
    guard_explicit_return!
    guard_leftover_scaffolding!
    guard_self_before_method_call!
    guard_reuses! "preparation_time_in_minutes", in: "total_time_in_minutes"
    guard_constant_for! 2, in: "preparation_time_in_minutes"
  end
end
