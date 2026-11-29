# docs/analysis.md defines the helpers in this file.
module Rosetta::Languages::Python::Analysis
  class Common < Rosetta::Engine::ExerciseAnalysis
    private
    ### Questions ###

    def all_functions
      found = []
      tree.each_descendant { |node| found << node if node.type == "function_definition" }
      found
    end

    def function_name(function) = function[:name]&.text
  end
end
