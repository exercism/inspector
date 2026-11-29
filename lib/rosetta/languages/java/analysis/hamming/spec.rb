# docs/analysis.md defines the helpers in this file.
# The tests create a Hamming with two strands, and call its
# getHammingDistance.
module Rosetta::Languages::Java::Analysis
  class Hamming < Common
    # A constructor or method over this many lines is doing more than the
    # exercise needs.
    MAX_LINES = 20

    guard_main_method!
    guard_print_statements!

    def call
      check_for_character_literals!
      check_for_reduce!
      check_for_long_methods!
    end

    private
    ### Checks ###

    # The distance counts the letters that differ, whatever they are. A
    # solution that names letters such as `'A'` gets only this comment.
    def check_for_character_literals!
      return unless contains_type?(tree, "character_literal")

      actionable!("java.hamming.avoid_character_literals")
      stop!
    end

    # Suggest `filter` and `count` in place of `reduce`.
    def check_for_reduce!
      actionable!("java.hamming.should_use_stream_filter_and_count") if contains?(tree, "{{_}}.reduce({{...}})")
    end

    # Each comment names every long constructor or method, such as
    # `methodNames: "getHammingDistance, countDifferences"`.
    def check_for_long_methods!
      constructors, methods = long_methods.partition { |method| method.type == "constructor_declaration" }
      actionable!("java.general.constructor_too_long", constructorNames: names(constructors)) if constructors.any?
      actionable!("java.general.method_too_long", methodNames: names(methods)) if methods.any?
    end

    ### Questions ###

    def long_methods = all_functions.select { |method| line_count(method).to_i > MAX_LINES }

    def names(methods) = methods.map { |method| function_name(method) }.uniq.join(", ")
  end
end
