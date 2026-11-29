# docs/analysis.md defines the helpers in this file.
# The exercise builds decrypt from the four earlier functions.
module Rosetta::Languages::Elm::Analysis
  class Secrets < Common
    guard_requires_each! "shiftBack", "setBits", "flipBits", "clearBits",
                         in: "decrypt",
                         comment: "elm.secrets.use_all_helper_functions",
                         type: :essential
  end
end
