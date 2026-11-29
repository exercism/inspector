# docs/analysis.md defines the helpers in this file.
# The tests call Acronym.abbreviate with a phrase.
module Rosetta::Languages::Ruby::Analysis
  class Acronym < Common
    # Suggest `map(&:chr)` in place of a block that only calls `chr`.
    guard_avoids! "{{_}}.map { |{{word}}| {{word}}.chr }", comment: "ruby.acronym.block_syntax.shorthand", type: :informative
  end
end
