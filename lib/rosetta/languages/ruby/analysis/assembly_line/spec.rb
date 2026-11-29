# docs/analysis.md defines the helpers in this file.
# The tests create an AssemblyLine with a speed, and call
# #production_rate_per_hour and #working_items_per_minute.
module Rosetta::Languages::Ruby::Analysis
  class AssemblyLine < Common
    guard_explicit_return!
    guard_leftover_scaffolding!
    guard_self_before_method_call!
    guard_reuses! "production_rate_per_hour", in: "working_items_per_minute"
    guard_constant_for! 221
  end
end
