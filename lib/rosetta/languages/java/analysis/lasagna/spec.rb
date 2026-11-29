# docs/analysis.md defines the helpers in this file.
# The tests call Lasagna's expectedMinutesInOven, remainingMinutesInOven,
# preparationTimeInMinutes and totalTimeInMinutes.
module Rosetta::Languages::Java::Analysis
  class Lasagna < Common
    guard_main_method!
    guard_print_statements!
    guard_todo_comments!
    guard_reuses! "expectedMinutesInOven", in: "remainingMinutesInOven"
    guard_reuses! "preparationTimeInMinutes", in: "totalTimeInMinutes"
  end
end
