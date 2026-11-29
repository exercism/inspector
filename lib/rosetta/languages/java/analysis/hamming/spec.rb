# docs/analysis.md defines the helpers in this file.
# The tests create a Hamming with two strands, and call its
# getHammingDistance.
module Rosetta::Languages::Java::Analysis
  class Hamming < Common
    guard_main_method!
    guard_print_statements!

    def call
      check_for_character_literals!
      check_for_reduce!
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
  end
end
