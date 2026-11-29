# docs/analysis.md defines the helpers in this file.
# The tests call needsLicense, chooseVehicle and calculateResellPrice. The
# exercise is about comparisons and `if`/`else`.
module Rosetta::Languages::JavaScript::Analysis
  class VehiclePurchase < Common
    # Both options end in this text.
    CHOICE = " is clearly the better choice.".freeze

    # needsLicense can return its comparison.
    guard_avoids_if! in: "needsLicense", comment: "javascript.vehicle-purchase.unnecessary_if_statement"

    def call
      check_for_early_return!("chooseVehicle")
      check_for_duplicate_text!
      check_for_early_return!("calculateResellPrice")
    end

    private
    ### Checks ###

    # The exercise teaches `else`, so an `if` that returns early gets a
    # comment that suggests it.
    def check_for_early_return!(name)
      conditional = find_type(body(function_named(name)), "if_statement")
      informative!("javascript.vehicle-purchase.use_if_else", function: name) if conditional && !conditional[:alternative]
    end

    # Choose the option first, and then build the text once.
    def check_for_duplicate_text!
      repeats = leaves(function_named("chooseVehicle")).count { |leaf| leaf.text == CHOICE }
      informative!("javascript.vehicle-purchase.avoid_duplicate_literal_usage") if repeats > 1
    end
  end
end
