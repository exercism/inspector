# docs/analysis.md defines the helpers in this file.
# The tests call canExecuteFastAttack, canSpy, canSignalPrisoner and
# canFreePrisoner with booleans. The exercise is about boolean operators, so
# each function can return one expression.
module Rosetta::Languages::JavaScript::Analysis
  class AnnalynsInfiltration < Common
    FUNCTIONS = %w[canExecuteFastAttack canSpy canSignalPrisoner canFreePrisoner].freeze

    # if (knightIsAwake) { return false } else { return true }
    guard_avoids! "true", "false", in: FUNCTIONS, comment: "javascript.annalyns-infiltration.must_not_use_literals",
                  type: :essential

    # return Boolean(archerIsAwake || prisonerIsAwake)
    guard_avoids! "Boolean({{...}})", in: FUNCTIONS, comment: "javascript.annalyns-infiltration.must_not_explicitly_cast",
                  type: :essential

    guard_avoids_if! in: %w[canExecuteFastAttack canSpy canSignalPrisoner],
                     comment: "javascript.annalyns-infiltration.can_simplify_conditionals"
  end
end
