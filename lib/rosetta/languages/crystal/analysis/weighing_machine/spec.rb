# docs/analysis.md defines the helpers in this file.
# The exercise asks for each property to be made with Crystal's macros:
# `getter precision`, `setter metric` and `property weight`.
module Rosetta::Languages::Crystal::Analysis
  class WeighingMachine < Common
    MACROS = { "getter" => "precision", "setter" => "metric", "property" => "weight" }.freeze

    def call
      MACROS.each do |macro, name|
        essential!("crystal.weighing-machine.missing_method", method_name: macro) unless declares?(macro, name)
      end
    end

    private
    # getter precision
    # getter precision : Int32
    # getter precision : Int32 = 0
    # getter precision = 0
    def declares?(macro, name)
      found = false
      tree.each_descendant do |node|
        next unless node.type == "call" && !node[:receiver] && node[:method]&.text == macro

        found ||= node[:arguments]&.named_children.to_a.any? { |argument| declared_name(argument) == name }
      end
      found
    end

    def declared_name(argument)
      case argument.type
      when "identifier" then argument.text
      when "type_declaration" then argument[:var]&.text
      when "assign" then argument[:lhs]&.text
      end
    end
  end
end
