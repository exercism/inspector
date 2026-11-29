# docs/analysis.md defines the helpers in this file.
module Rosetta::Languages::Elm::Analysis
  class Common < Rosetta::Engine::ExerciseAnalysis
    ### Guards ###

    class << self
      # A comment if any of the codes is missing from the named function.
      #   guard_requires_each! "shiftBack", "setBits", in: "decrypt", comment: "elm.secrets.use_all_helper_functions"
      def guard_requires_each!(*codes, comment:, type: :actionable, **where)
        guards << [:check_requires_each!, codes, where.fetch(:in), comment, type]
      end

      # Elm only allows declarations at the top level of a file, so read a
      # code that doesn't parse there as the body of a value. Try the top
      # level first, because the grammar reads `import String` in a body as
      # a call to a function called `import`.
      # Set.diff  ->  x =\n    Set.diff
      def pattern(code)
        (@patterns ||= {})[code] ||= begin
          Rosetta::Engine::CodePattern[language, code]
        rescue ArgumentError
          Rosetta::Engine::CodePattern[language, code, inside: "x =\n    {{pattern}}"]
        end
      end
    end

    private
    ### Checks ###

    def check_requires_each!(codes, name, key, type)
      function = function_named(name)
      comment!(type, key) if function && codes.any? { |code| !contains?(function, code) }
    end

    ### Questions ###

    def all_functions = tree.children.select { |node| node.type == "value_declaration" }
    def function_name(function) = function.children.first.children.first.text
    def declaration_named(name) = all_functions.find { |function| function_name(function) == name }

    # A function counts as using the code in the functions it calls, so a
    # student can move part of the work into a helper. This gives the
    # function's arguments and body, and those of every function in the
    # module that it calls, directly or through another one. It leaves out
    # the names in their definitions, so "maze" only matches a call to
    # `maze`:
    #
    #   maze depth = branch (mazeOfDepth depth)
    #   mazeOfDepth depth = room depth  ->  maze uses `room`
    def function_named(name)
      functions = []
      names = [name]
      while (next_name = names.shift)
        function = declaration_named(next_name)
        next if function.nil? || functions.include?(function)

        functions << function
        names.concat(called_names(function))
      end
      Rosetta::Engine::Node.new("function_with_helpers", functions.flat_map { |function| parts(function) }) if functions.any?
    end

    # A code can also be the type of a node, such as :case_of_expr, for
    # code that a pattern can't match. A pattern for a `case` or a `let`
    # would have to spell out its branches or its values.
    def contains?(node, *codes, bindings: {})
      types, patterns = codes.partition { |code| code.is_a?(Symbol) }
      return true if types.any? && has_type?(node, types)

      patterns.any? && super(node, *patterns, bindings:)
    end

    def patterns(codes) = codes.map { |code| Common.pattern(code) }

    def has_type?(node, types)
      found = false
      node&.each_descendant { |descendant| found ||= types.include?(descendant.type.to_sym) }
      found
    end

    # The function's arguments, in an `arguments` node, and its body.
    def parts(function) = [Rosetta::Engine::Node.new("arguments", function.children.first.children.drop(1)), function.children.last]

    def called_names(function)
      names = []
      function.children.last.each_descendant do |node|
        names << node.children.first.text if node.type == "value_qid" && node.children.one?
      end
      names
    end

    # rootForTeam : { a | team : Team } -> Bool
    def signature_of(name) = tree.children.find { |node| node.type == "type_annotation" && node[:name]&.text == name }

    # Whether a pattern of the function (see function_named) destructures
    # with this kind of pattern, in its arguments, a `let`, a lambda or a
    # `case`. It looks inside each pattern too, so the `_` in `(_, x)`
    # counts.
    # destructures?(function, :let, :tuple) holds for `let (a, b) = pair in a`.
    def destructures?(function, place, kind)
      patterns_in(function, place).any? { |pattern| has_kind?(pattern, kind) }
    end

    def patterns_in(function, place)
      return [] unless function
      return function.children.select { |part| part.type == "arguments" } if place == :arguments

      patterns = []
      function.each_descendant do |node|
        case [place, node.type]
        when [:let, "value_declaration"], [:case, "case_of_branch"] then patterns << node[:pattern]
        when [:lambda, "anonymous_function_expr"] then patterns.concat(node.children.select { |child| child.field == "param" })
        end
      end
      patterns.compact
    end

    # Each kind is the type of its pattern, apart from `as` and strings.
    # (Ticket t)  ->  :named
    # ({ status } as ticket)  ->  :as
    # "Jane"  ->  :string
    KINDS = { tuple: "tuple_pattern", ignore: "anything_pattern", named: "union_pattern", record: "record_pattern" }.freeze

    def has_kind?(pattern, kind)
      found = false
      pattern.each_descendant do |node|
        case kind
        when :as then found ||= node.children.any? { |child| child.type == "as" }
        when :string then found ||= node.type == "literal"
        else found ||= node.type == KINDS.fetch(kind)
        end
      end
      found
    end
  end
end
