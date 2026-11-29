# docs/analysis.md defines the helpers in this file.
# The tests call expectedMinutesInOven, preparationTimeInMinutes and
# elapsedTimeInMinutes.
module Rosetta::Languages::Elm::Analysis
  class LuciansLusciousLasagna < Common
    guard_requires! "preparationTimeInMinutes",
                    in: "elapsedTimeInMinutes",
                    comment: "elm.lucians-luscious-lasagna.reuse_functions",
                    type: :essential
  end
end
