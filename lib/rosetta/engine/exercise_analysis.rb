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

    class << self
      # The checks turned on by the exercise's guard declarations, each
      # with its arguments. A guard names a check and runs it before `call`.
      def guards = @guards ||= []

      # A comment if any of the codes appears, in the named functions or,
      # with no `in:`, anywhere in the solution.
      #   guard_avoids! "Enum.{{_}}({{...}})", in: "count", comment: "elixir.bird-count.no_enum", type: :essential
      def guard_avoids!(*codes, comment:, type: :actionable, **where)
        guards << [:check_avoids!, codes, where[:in], comment, type]
      end

      # A comment if none of the codes appears in one of the named functions,
      # or, with no `in:`, anywhere in the solution.
      #   guard_requires! "File.open({{_}}, [:write])", in: "open_log", comment: "elixir.newsletter.open_log_uses_option_write"
      def guard_requires!(*codes, comment:, type: :actionable, **where)
        guards << [:check_requires!, codes, where[:in], comment, type]
      end

      # A comment for each helper that the named function doesn't call. The
      # comment gets `method` and `helper` as params.
      #   guard_reuses! "preparation_time_in_minutes", in: "total_time_in_minutes"
      def guard_reuses!(*helpers, comment: reuse_comment, type: :actionable, **where)
        guards << [:check_reuses!, helpers, where.fetch(:in), comment, type]
      end

      # A comment if the number appears as a literal inside a function, where
      # the exercise expects a named constant. The comment gets `number`.
      #   guard_constant_for! 221
      def guard_constant_for!(number, comment: constant_comment, type: :actionable, **where)
        guards << [:check_constant_for!, number, where[:in], comment, type]
      end

      # The language's comment keys for guard_reuses! and
      # guard_constant_for!, such as "ruby.general.reuse_method". Each
      # language's Common defines them.
      def reuse_comment = raise(NotImplementedError, "#{self} has no reuse_comment")
      def constant_comment = raise(NotImplementedError, "#{self} has no constant_comment")
    end

    def call = nil

    def comments = @comments ||= []

    # The Spec of the language, such as Ruby::Common::Spec for
    # Ruby::Analysis::TwoFer.
    def self.language = Rosetta::Engine.language_module(self)::Common::Spec

    private
    ### Guard checks ###

    def check_avoids!(codes, names, key, type)
      comment!(type, key) if scopes(names).any? { |scope| contains?(scope, *codes) }
    end

    def check_requires!(codes, names, key, type)
      found = scopes(names)
      comment!(type, key) if found.any? && found.any? { |scope| !contains?(scope, *codes) }
    end

    def check_reuses!(helpers, name, key, type)
      function = function_named(name)
      return unless function

      helpers.each do |helper|
        next if leaves(function).any? { |leaf| leaf.text == helper }

        comment!(type, key, method: name, helper:)
      end
    end

    def check_constant_for!(number, names, key, type)
      used = scopes(names, functions: true).any? { |scope| leaves(scope).any? { |leaf| leaf.text == number.to_s } }
      comment!(type, key, number:) if used
    end

    # The named functions that the solution defines, or the whole tree if
    # there are no names. With `functions: true` and no names, every function.
    def scopes(names, functions: false)
      return Array(names).filter_map { |name| function_named(name) } if names
      return all_functions if functions

      [tree]
    end

    # Each language's Common finds its functions, because each language
    # defines them differently.
    def all_functions = raise(NotImplementedError, "#{self.class} has no all_functions")
    def function_named(name) = all_functions.find { |function| function_name(function) == name }
    def function_name(_function) = raise(NotImplementedError, "#{self.class} has no function_name")

    def leaves(node)
      found = []
      node&.each_descendant { |descendant| found << descendant if descendant.leaf? }
      found
    end

    def comment!(type, key, **params) = send(:"#{type}!", key, **params)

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

    # The code of the node as the student wrote it, for a comment that
    # quotes it, such as "1e12" where the tree holds the number's value. A
    # node that a stage built has no place in the source, so it gives the
    # tree's own text.
    def source_of(node) = node.span ? source.byteslice(node.span.begin...node.span.end) : text_of(node)

    # How many lines of the source the node covers, such as a method's
    # length, or nil for a node that a stage built.
    def line_count(node) = node.span && (source.byteslice(node.span.begin...node.span.end).count("\n") + 1)

    # The text of each comment in the main file, which the tree no longer
    # holds (see ExtractComments), such as "# TODO: tidy up".
    def code_comments = tree.comments.to_a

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
