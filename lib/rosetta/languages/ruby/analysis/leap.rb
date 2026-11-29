# docs/analysis.md defines the helpers in this file.
# The tests call Year.leap? with a year.
module Rosetta::Languages::Ruby::Analysis
  class Leap < ExerciseAnalysis
    TARGET_MODULE = "Year".freeze
    TARGET_METHOD = "leap?".freeze

    def call
      check_for_standard_library!
      refer_to_mentor!
    end

    private
    ### Checks ###

    # Ask for the rule to be written out, because the exercise is about
    # writing it.
    def check_for_standard_library!
      actionable!("ruby.leap.std_lib") if uses_standard_library?
    end

    ### Questions ###

    def uses_standard_library? = contains?(body, "Date.leap?({{...}})", "Date.gregorian_leap?({{...}})", "Date.julian_leap?({{...}})")
  end
end
