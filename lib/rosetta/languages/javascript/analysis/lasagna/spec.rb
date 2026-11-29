# docs/analysis.md defines the helpers in this file.
# The tests read EXPECTED_MINUTES_IN_OVEN, and call remainingMinutesInOven,
# preparationTimeInMinutes and totalTimeInMinutes. The stub defines
# PREPARATION_MINUTES_PER_LAYER.
module Rosetta::Languages::JavaScript::Analysis
  class Lasagna < Common
    def call
      check_for_variable_constant!
      check_for_magic_number!("remainingMinutesInOven", 40, "EXPECTED_MINUTES_IN_OVEN")
      check_for_magic_number!("preparationTimeInMinutes", 2, "PREPARATION_MINUTES_PER_LAYER")
      check_reuse!
    end

    private
    ### Checks ###

    # export let EXPECTED_MINUTES_IN_OVEN = 40
    def check_for_variable_constant!
      kind, = top_level_variables_not_const.find { |_, variable| variable[:name].text == "EXPECTED_MINUTES_IN_OVEN" }
      informative!("javascript.general.prefer_const_over_let_and_var", kind:, name: "EXPECTED_MINUTES_IN_OVEN") if kind
    end

    # A named constant says what the number means.
    def check_for_magic_number!(name, number, constant)
      return unless leaves(function_named(name)).any? { |leaf| leaf.type == "number" && leaf.text == number.to_s }

      actionable!("javascript.general.replace_magic_with_identifier", literal: number.to_s, identifier: constant)
    end

    # The total time is the preparation time plus the time in the oven.
    def check_reuse!
      total = function_named("totalTimeInMinutes")
      return if !total || contains?(total, "preparationTimeInMinutes({{...}})")

      actionable!("javascript.lasagna.must_call_preparation_time_in_minutes",
        target: "totalTimeInMinutes", function: "preparationTimeInMinutes")
    end
  end
end
