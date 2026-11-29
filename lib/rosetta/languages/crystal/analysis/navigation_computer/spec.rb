# docs/analysis.md defines the helpers in this file.
module Rosetta::Languages::Crystal::Analysis
  class NavigationComputer < Common
    def call
      check_for_converted_literals!
    end

    private
    # A number written with a suffix already has its type, so converting
    # a literal is only a longer way to write it.
    # 4_400_000_000.to_i64  ->  4_400_000_000_i64
    def check_for_converted_literals!
      actionable!("crystal.navigation-computer.to_i") if converted_literal?
    end

    def converted_literal?
      found = false
      tree.each_descendant do |node|
        found ||= node.type == "call" && node[:receiver]&.type == "integer" && node[:method]&.text&.match?(/\Ato_[iu]\d*\z/)
      end
      found
    end
  end
end
