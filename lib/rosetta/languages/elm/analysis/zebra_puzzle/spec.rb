# docs/analysis.md defines the helpers in this file.
# The tests call drinksWater and ownsZebra, which each return a nationality.
module Rosetta::Languages::Elm::Analysis
  class ZebraPuzzle < Common
    def call
      check_for_hardcoded_answers!
    end

    private
    ### Checks ###

    # Ask the student to solve the puzzle, when a function only returns
    # the answer, such as `drinksWater = Just Norwegian`.
    def check_for_hardcoded_answers!
      essential!("elm.zebra-puzzle.do_not_hardcode_solution") if ["drinksWater", "ownsZebra"].any? { |name| hardcoded?(name) }
    end

    ### Questions ###

    # A name, such as `Norwegian` or `norwegian`, and no code that works
    # it out.
    def hardcoded?(name)
      answer = match(declaration_named(name), "#{name} = Just {{answer}}")&.fetch("answer")
      ["upper_case_qid", "value_qid"].include?(answer&.type)
    end
  end
end
