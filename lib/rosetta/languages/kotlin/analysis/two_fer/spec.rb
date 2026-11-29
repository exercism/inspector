# docs/analysis.md defines the helpers in this file.
# The tests call twofer with a name and without one, so a default value of
# "you" and a string template give the whole answer:
#
#   fun twofer(name: String = "you") = "One for $name, one for me."
module Rosetta::Languages::Kotlin::Analysis
  class TwoFer < Common
    guard_avoids_nodes! :if_expression, :when_expression, in: "twofer", comment: "kotlin.two_fer.use_condition"
    guard_avoids_nodes! :for_statement, :while_statement, :do_while_statement, in: "twofer", comment: "kotlin.two_fer.use_loop"
    guard_avoids! "return {{_}}", in: "twofer", comment: "kotlin.two_fer.no_need_return"

    def call
      actionable!("kotlin.two_fer.too_many_function") if twofers.size > 1
      check_parameters! if twofers.one?
      actionable!("kotlin.two_fer.no_string_template") if builds_the_string_by_hand?
    end

    private
    ### Checks ###

    # A second parameter, a parameter that can be null, or a default other
    # than "you" each need code that a default of "you" makes unneeded.
    def check_parameters!
      twofer = twofers.first
      parameter = parameters(twofer).first
      default = default_value(twofer, parameter) if parameter

      actionable!("kotlin.two_fer.wrong_param") if parameters(twofer).size > 1
      actionable!("kotlin.two_fer.use_nullable_type") if nodes(parameter).any? { |node| node.type == "nullable_type" }
      actionable!("kotlin.two_fer.wrong_default_value") if default && !string?(default, "you")
    end

    ### Questions ###

    memoize
    def twofers = functions_named("twofer")

    # "One for " + name + ", one for me."
    # String.format("One for %s, one for me.", name)
    def builds_the_string_by_hand?
      twofers.any? do |twofer|
        contains?(twofer, "{{_}} + {{_}}") || nodes(twofer).any? { |node| node.type == "simple_identifier" && node.text == "format" }
      end
    end
  end
end
