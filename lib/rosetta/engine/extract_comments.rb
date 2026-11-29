module Rosetta::Engine
  # Takes every node of the comment types out of the tree, with its
  # children, before a language's GenerateAST steps (see
  # Language.comments_are), and keeps the text of each one on the root as
  # `comments`. A comment never changes whether a solution works, so the
  # stages and the representation never see one, and an analysis can still
  # read them:
  #
  #   x = 1 # the answer  ->  (program (assignment x 1)), comments: ["# the answer"]
  class ExtractComments
    include Mandate
    include TreeHelpers

    initialize_with :tree, :types

    def call
      tree.comments = []
      return tree if types.empty?

      each_node(tree) { |node, _| tree.comments << text_of(node) if types.include?(node.type) }
      drop(tree, "[#{types.map { |type| "(#{type})" }.join(' ')}]")
    end
  end
end
