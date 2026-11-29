# docs/analysis.md defines the helpers in this file.
# The tests create a Wizard and a Warrior, which extend Fighter, and call
# their methods.
module Rosetta::Languages::Java::Analysis
  class WizardsAndWarriors < Common
    CLASSES = %w[Wizard Warrior].freeze
    OVERRIDES = %w[toString isVulnerable getDamagePoints].freeze

    guard_main_method!
    guard_print_statements!
    guard_todo_comments!

    def call
      check_for_override_annotations!
    end

    private
    ### Checks ###

    def check_for_override_annotations!
      informative!("java.wizards-and-warriors.use_override_annotation") if overrides.any? { |method| !override?(method) }
    end

    ### Questions ###

    def overrides = CLASSES.flat_map { |name| methods_of(name) }.select { |method| OVERRIDES.include?(function_name(method)) }

    def override?(method)
      modifiers(method).any? { |modifier| modifier.type == "marker_annotation" && modifier[:name]&.text == "Override" }
    end
  end
end
