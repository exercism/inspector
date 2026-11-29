# docs/analysis.md defines the helpers in this file.
# The exercise builds showDateTime from the two earlier functions.
module Rosetta::Languages::Elm::Analysis
  class KurokosClock < Common
    guard_requires_each! "showLocalDate", "showLocalTime",
                         in: "showDateTime",
                         comment: "elm.kurokos-clock.use_showLocalDate_and_showLocalTime",
                         type: :essential
  end
end
