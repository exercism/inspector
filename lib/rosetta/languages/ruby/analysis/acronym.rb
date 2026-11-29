# docs/analysis.md defines the helpers in this file.
# The tests call Acronym.abbreviate with a phrase.
module Rosetta::Languages::Ruby::Analysis
  class Acronym < ExerciseAnalysis
    def call
      check_for_block_that_only_calls_chr!
    end

    private
    ### Checks ###

    # Suggest `map(&:chr)` in place of a block that only calls `chr`.
    def check_for_block_that_only_calls_chr!
      informative!("ruby.acronym.block_syntax.shorthand") if maps_with_a_block_that_only_calls_chr?
    end

    ### Questions ###

    memoize
    def abbreviate_method = find_singleton_method("Acronym", "abbreviate")

    def phrase = parameters(abbreviate_method, "{{phrase}}")

    def maps_with_a_block_that_only_calls_chr?
      phrase && body_is?(abbreviate_method,
                         '{{phrase}}.tr("-", " ").split({{...}}).map { |{{word}}| {{word}}.chr }.join.upcase',
                         bindings: phrase)
    end
  end
end
