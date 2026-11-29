# docs/analysis.md defines the helpers in this file.
# The tests call each function with a stack of cards. The exercise is about
# the methods that search an array.
module Rosetta::Languages::JavaScript::Analysis
  class ElysesAnalyticEnchantments < Common
    # Each function, with the array method that does its job.
    METHODS = {
      "doesStackIncludeCard" => "includes",
      "getCardPosition" => "indexOf",
      "getFirstEvenCardPosition" => "findIndex",
      "getFirstOddCard" => "find",
      "doesStackIncludeOddCard" => "some",
      "isEachCardEven" => "every"
    }.freeze

    def call
      check_for_loops!
      check_for_built_in_methods!
    end

    private
    ### Checks ###

    # A loop does what the methods do, so the methods don't need checking.
    def check_for_loops!
      return unless loop_in(tree)

      actionable!("javascript.elyses-analytic-enchantments.must_avoid_imperative_loop")
      stop!
    end

    # Name the first method that is missing, and leave the rest for later.
    def check_for_built_in_methods!
      METHODS.each do |name, method|
        function = function_named(name)
        next if !function || contains?(function, "{{_}}.#{method}({{...}})")

        actionable!("javascript.general.prefer_built_in_method", type: "Array", method:)
        stop!
      end
    end
  end
end
