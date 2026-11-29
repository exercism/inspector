# docs/analysis.md defines the helpers in this file.
# The tests call GameMaster's describe with a character, a destination, a
# travel method, or a mix of them. Each describe that takes several of
# them can call the describe methods that take one.
module Rosetta::Languages::Java::Analysis
  class WizardsAndWarriors2 < Common
    guard_main_method!
    guard_print_statements!
    guard_string_concatenation!

    def call
      check_for_reuse!
    end

    private
    ### Checks ###

    def check_for_reuse!
      actionable!("java.wizards-and-warriors-2.reuse_code_from_describe_two_params") if repeats_describe?(2)
      actionable!("java.wizards-and-warriors-2.reuse_code_from_describe_three_params") if repeats_describe?(3)
    end

    ### Questions ###

    # Whether a describe with this many parameters calls no other describe.
    def repeats_describe?(count)
      methods_named("describe").any? { |method| parameters(method).size == count && !calls?(method, "describe") }
    end
  end
end
