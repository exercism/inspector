# docs/analysis.md defines the helpers in this file.
# TypeScript is JavaScript with types, so its analysis asks JavaScript's
# questions, and only adds how TypeScript writes a parameter.
module Rosetta::Languages::TypeScript::Analysis
  class Common < Rosetta::Languages::JavaScript::Analysis::Common
    # An exercise's analysis can subclass JavaScript's for the same exercise
    # and include this module, as two-fer's does.
    module Parameters
      private
      # TypeScript wraps each parameter in a node that also holds its type
      # and its default value.
      # name: string = "you"  ->  (required_parameter pattern: name type: string value: "you")
      def parameter_name(parameter)
        return super unless %w[required_parameter optional_parameter].include?(parameter&.type)

        super(parameter[:pattern])
      end

      def rest_parameter?(parameter) = super || super(parameter&.[](:pattern))

      # The type given to the parameter, such as `string` in `name: string`.
      def parameter_type(parameter) = parameter&.[](:type)&.named_children&.first
    end

    include Parameters

    def self.track = "typescript"
  end
end
