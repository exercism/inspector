# docs/analysis.md defines the helpers in this file.
# The tests create a HighScores with a list of scores, and call its methods.
module Rosetta::Languages::Ruby::Analysis
  class HighScores < Common
    guard_indentation!

    # Suggest `attr_reader` in place of a method that returns the scores.
    guard_avoids! "def scores; @scores; end", comment: "ruby.high-scores.attr_reader"
  end
end
