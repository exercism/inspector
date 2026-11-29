# docs/analysis.md defines the helpers in this file.
# The tests call TwoFer.Speak with a name and without one.
module Rosetta::Languages::CSharp::Analysis
  class TwoFer < Common
    guard_avoids! "string.Concat({{...}})", "String.Concat({{...}})",
                  comment: "csharp.two-fer.use_string_interpolation_not_string_concat"
    guard_avoids! "string.IsNullOrEmpty({{_}})", "String.IsNullOrEmpty({{_}})",
                  comment: "csharp.two-fer.use_null_coalescing_operator_not_is_null_or_empty"
    guard_avoids! "string.IsNullOrWhiteSpace({{_}})", "String.IsNullOrWhiteSpace({{_}})",
                  comment: "csharp.two-fer.use_null_coalescing_operator_not_is_null_or_white_space"
    guard_general_idioms!

    def call
      check_for_overload!
      check_default_value!
    end

    private
    ### Checks ###

    # A default value for the name does the work of a second `Speak` with
    # no parameters.
    def check_for_overload!
      essential!("csharp.two-fer.use_default_value_not_overloads") if speak_methods.any? { |method| parameters(method).empty? }
    end

    # Suggest "you" as the default. A default of `null`, with `??` in the
    # body, is just as good.
    # string Speak(string name = "Bob")  ->  string Speak(string name = "you")
    def check_default_value!
      default = speak_parameter && default_value(speak_parameter)
      return unless other_default?(default)

      actionable!("csharp.two-fer.invalid_default_value", name: speak_parameter[:name].text, value: code_of(default))
    end

    ### Questions ###

    memoize
    def speak_methods = methods_in("TwoFer", "Speak")

    def speak_parameter = speak_methods.filter_map { |method| parameters(method).first }.first

    def other_default?(value) = value&.leaf? && value.type != "null_literal" && !(value.quoted && value.text == "you")

    # A string's value is its text in quotes.
    def code_of(value) = value.quoted ? "\"#{value.text}\"" : value.text
  end
end
