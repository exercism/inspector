# docs/analysis.md defines the helpers in this file.
# The tests call Year.leap? with a year.
module Rosetta::Languages::Ruby::Analysis
  class Leap < ExerciseAnalysis
    def call
      check_for_standard_library!
    end

    private
    ### Checks ###

    # Ask for the rule to be written out, because the exercise is about
    # writing it.
    def check_for_standard_library!
      actionable!("ruby.leap.std_lib") if uses_standard_library?
    end

    ### Questions ###

    memoize
    def leap_method = find_singleton_method("Year", "leap?")

    def uses_standard_library?
      contains?(body(leap_method), "Date.leap?({{...}})", "Date.gregorian_leap?({{...}})", "Date.julian_leap?({{...}})")
    end
  end
end
