# docs/analysis.md defines the helpers in this file.
module Rosetta::Languages::Crystal::Analysis
  class CastleDinner < Common
    guard_reuse! "check_drink?", in: "replace_drink",
                 item_1: "CastleDinner.replace_drink", item_2: "CastleDinner.check_drink?"

    def call
      check_for_or!
    end

    private
    # `check_drink?(drink) || "Apple juice"` replaces a drink that fails
    # the check, with no conditional.
    def check_for_or!
      replace_drink = function_named("replace_drink")
      return unless replace_drink

      if contains?(replace_drink, "{{_}} || {{_}}")
        celebratory!("crystal.castle-dinner.uses_or")
      else
        actionable!("crystal.castle-dinner.use_or")
      end
    end
  end
end
