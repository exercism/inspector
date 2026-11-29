# docs/analysis.md defines the helpers in this file.
# The tests create a NeedForSpeed car and a RaceTrack, and call their
# methods. Each method can be one comparison.
module Rosetta::Languages::Java::Analysis
  class NeedForSpeed < Common
    guard_main_method!
    guard_print_statements!
    guard_avoids_conditionals! in: "batteryDrained", comment: "java.need-for-speed.avoid_conditional_logic"
    guard_avoids_loops! in: "canFinishRace", comment: "java.need-for-speed.avoid_loops"
  end
end
