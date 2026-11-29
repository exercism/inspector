# docs/analysis.md defines the helpers in this file.
# The tests create a HighScores with a list of scores, and call its methods.
module Rosetta::Languages::Ruby::Analysis
  class HighScores < ExerciseAnalysis
    METHODS = ["def initialize(scores); @scores = scores; end",
               "def personal_best; scores.max; end",
               "def latest; scores.last; end",
               "def personal_top_three; scores.max(3); end",
               "def latest_is_personal_best?; latest == personal_best; end"].freeze

    def call
      check_structure!
      check_reader!
      refer_to_mentor!
    end

    private
    ### Checks ###

    # Leave anything but the five methods and a reader for the scores to a
    # mentor.
    def check_structure!
      refer_to_mentor! unless target_class && defines_the_methods?
    end

    # Suggest `attr_reader` in place of a method that returns the scores.
    def check_reader!
      approve_if_indented! if uses_attr_reader?
      approve_if_indented!(:actionable, "ruby.high-scores.attr_reader") if writes_the_reader_by_hand?
    end

    ### Questions ###

    # The class has six members, which are the methods in any order, and
    # a reader for the scores.
    memoize
    def target_class = find(tree, "class HighScores; {{_}}; {{_}}; {{_}}; {{_}}; {{_}}; {{_}}; end")

    def defines_the_methods? = METHODS.all? { |method| contains?(target_class, method) }
    def uses_attr_reader? = contains?(target_class, "attr_reader :scores")
    def writes_the_reader_by_hand? = contains?(target_class, "def scores; @scores; end")
  end
end
