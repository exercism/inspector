# docs/analysis.md defines the helpers in this file.
# The tests call twoFer with a name and without one. JavaScript's analysis
# asks the same questions, with TypeScript's comment keys and a check of the
# parameter's type.
module Rosetta::Languages::TypeScript::Analysis
  class TwoFer < Rosetta::Languages::JavaScript::Analysis::TwoFer
    include Common::Parameters

    # The types `String`, `Number`, `Boolean` and `Object` are the boxed
    # objects, where the primitive types are written in lower case.
    BOXED_TYPES = %w[String Number Boolean Object].freeze

    # "One for " + name + ", one for me."
    guard_avoids! '"{{_}}" + {{_}}', '{{_}} + "{{_}}"', in: "twoFer", comment: "typescript.general.prefer_templated_strings"

    # if (name == undefined)
    guard_avoids! "{{_}} == {{_}}", "{{_}} != {{_}}", in: "twoFer", comment: "typescript.general.prefer_strict_equality"

    # export { twoFer }
    guard_avoids! "export { {{...}} }", comment: "typescript.two-fer.export_inline", type: :informative

    def self.track = "typescript"
    def self.explicit_default_comment = "typescript.two-fer.optimise_explicitly_default_value"

    def call
      check_for_boxed_type!
      check_for_return_type!
      super
    end

    private
    ### Checks ###

    # name: String  ->  name: string
    def check_for_boxed_type!
      type = parameter_type(parameters(twofer).first)
      return unless type&.type == "type_identifier" && BOXED_TYPES.include?(type.text)

      essential!("typescript.general.unexpected_boxed_type", "boxed.type": type.text, "literal.type": type.text.downcase)
    end

    # An exported function with a return type fails to compile if a change
    # to it returns another type.
    #   export function twoFer(name = "you") {  ->  signature: "function twoFer(name = "you")"
    def check_for_return_type!
      return unless twofer && !definition(twofer)[:return_type]

      signature = signature(twofer)
      actionable!("typescript.general.prefer_explicit_return_type", signature:) if signature
    end

    ### Questions ###

    # The comment shows the type of one item.
    # ...names: string[]  ->  string
    def splat_type(parameter)
      type = parameter_type(parameter)
      type&.type == "array_type" ? type.named_children.first : "any"
    end
  end
end
