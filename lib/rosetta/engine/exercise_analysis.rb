module Rosetta::Engine
  # Each exercise's analysis is a class that subclasses this one, in the
  # language's `analysis/` folder (see Analysis). Its `call` method is a
  # list of checks, and each check can end the analysis with a comment.
  # If no check ends it, the analysis ends with no comment, which leaves
  # the solution to a mentor:
  #
  #   class Leap < Rosetta::Engine::ExerciseAnalysis
  #     def call
  #       actionable!("ruby.leap.std_lib") if contains?(tree, "Date.leap?({{...}})")
  #     end
  #   end
  #
  # A check asks the solution questions, and answers them by matching code
  # patterns (see CodePattern) against the analysis's tree of the
  # solution's main file. docs/analysis.md describes every helper.
  class ExerciseAnalysis
    include Mandate
    include TreeHelpers

    initialize_with :tree, :source

    TYPES = %w[essential actionable informative celebratory].freeze

    # Runs the exercise's guards, then its `call`, and returns its comments.
    def self.call(...)
      analysis = new(...)
      catch(:finished) do
        guards.each { |check, *args| analysis.send(check, *args) }
        analysis.()
      end
      analysis.comments
    end

    # The checks turned on by the exercise's guard declarations, such as
    # Ruby's `guard_explicit_return!`, each with its arguments.
    def self.guards = @guards ||= []

    def call = nil

    def comments = @comments ||= []

    # The Spec of the language, such as Ruby::Common::Spec for
    # Ruby::Analysis::TwoFer.
    def self.language = Rosetta::Engine.language_module(self)::Common::Spec

    private
    ### Ending the analysis ###

    # Add a comment of this type, such as `actionable!("ruby.leap.std_lib")`.
    # An essential comment also ends the analysis. A param that is a node
    # gives its code:
    # name_variable: <the node of `name`>  ->  name_variable: "name"
    TYPES.each do |type|
      define_method(:"#{type}!") do |key, **params|
        comment = { comment: key, params: params.transform_values { |value| value.is_a?(Node) ? text_of(value) : value }, type: }
        comment.delete(:params) if params.empty?
        comments << comment
        throw :finished if type == "essential"
      end
    end

    # End the analysis with the comments it has so far.
    def stop! = throw(:finished)

    ### Questions ###

    # The bindings of the first of the codes that matches the node itself,
    # or nil. A word in bindings must match the same code.
    def match(node, *codes, bindings: {})
      return unless node

      patterns(codes).each do |pattern|
        next unless Rosetta::Engine.could_match?(pattern, node.type)

        matched = pattern.match(node, bindings)
        return matched if matched
      end
      nil
    end

    def matches?(node, *codes, bindings: {}) = !match(node, *codes, bindings:).nil?

    # The first node inside the node, or the node itself, that matches one
    # of the codes, or nil.
    def find(node, *codes, bindings: {}) = all_matches(node, codes, bindings).first

    def contains?(node, *codes, bindings: {}) = !find(node, *codes, bindings:).nil?

    # How many nodes inside the node match one of the codes. A match inside
    # another match doesn't count, so an `elsif` counts as part of its `if`.
    def count(node, *codes, bindings: {})
      found = all_matches(node, codes, bindings)
      found.count { |match| found.none? { |other| !other.equal?(match) && inside?(match, other) } }
    end

    # Whether the main file is indented in steps of this many spaces (see
    # IndentedInSteps).
    def indented_in_steps_of?(width) = IndentedInSteps.(source, width)

    def all_matches(node, codes, bindings)
      return [] unless node

      found = []
      node.each_descendant { |descendant| found << descendant if matches?(descendant, *codes, bindings:) }
      found
    end

    def inside?(node, other)
      found = false
      other.each_descendant { |descendant| found ||= descendant.equal?(node) }
      found
    end

    def patterns(codes) = codes.map { |code| CodePattern[self.class.language, code] }
  end
end
