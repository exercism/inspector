# docs/analysis.md defines the helpers in this file.
# The tests call Secrets' shiftBack, setBits, flipBits and clearBits. The
# exercise teaches the bitwise operators, and each method needs one.
module Rosetta::Languages::Java::Analysis
  class Secrets < Common
    OPERATORS = { "shiftBack" => ">>>", "setBits" => "|", "flipBits" => "^", "clearBits" => "&" }.freeze

    guard_main_method!
    guard_print_statements!
    guard_avoids_conditionals! comment: "java.secrets.avoid_conditional_logic"

    def call
      check_operators!
      check_for_bitwise_not!
    end

    private
    ### Checks ###

    # Name the first method without its operator.
    def check_operators!
      OPERATORS.each do |name, operator|
        method = function_named(name)
        next if method.nil? || uses?(method, operator)

        essential!("java.secrets.use_bitwise_operator", operatorToUse: operator, calledMethod: name)
      end
    end

    # Suggest `value & ~mask` to clear the bits.
    def check_for_bitwise_not!
      clear_bits = function_named("clearBits")
      informative!("java.secrets.prefer_bitwise_not") if clear_bits && !contains?(clear_bits, "~{{_}}")
    end

    ### Questions ###

    def uses?(method, operator) = contains?(method, "{{_}} #{operator} {{_}}")
  end
end
