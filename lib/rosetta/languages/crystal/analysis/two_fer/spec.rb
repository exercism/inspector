# docs/analysis.md defines the helpers in this file.
module Rosetta::Languages::Crystal::Analysis
  class TwoFer < Common
    guard_avoids! "{{_}} + {{_}}", in: "two_fer", comment: "crystal.two-fer.string_concatenation"

    def call
      check_default_parameter!
    end

    private
    # A default other than "you", such as `name = nil`, needs a conditional
    # in the body to pass the tests.
    def check_default_parameter!
      defaults = two_fers.filter_map { |method| params(method).first }.filter_map { |param| default_value(param) }
      return if defaults.empty? || defaults.any? { |default| default.type == "literal" && default.text == "you" }

      actionable!("crystal.two-fer.incorrect_default_param")
    end

    def two_fers = all_functions.select { |method| function_name(method) == "two_fer" }
  end
end
