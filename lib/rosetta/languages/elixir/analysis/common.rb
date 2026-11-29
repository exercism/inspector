# docs/analysis.md defines the helpers in this file.
module Rosetta::Languages::Elixir::Analysis
  class Common < Rosetta::Engine::ExerciseAnalysis
    DEFINITIONS = %w[def defp defmacro defmacrop defguard defguardp].freeze

    # The calls that walk a list for the student, in an exercise that asks
    # for recursion.
    LIST_WALKS = ["Enum.{{_}}", "Stream.{{_}}", "List.{{_}}", "for {{...}}"].freeze

    # Each common check, by the name of its comment. guard_common_checks!
    # turns them all on, apart from the ones it is told to leave out.
    COMMON_CHECKS = {
      use_function_capture: :check_for_function_capture!,
      list_prepend_head: :check_for_list_prepend_head!,
      raise_fn_clause_error: :check_for_raised_function_clause_error!,
      unless_with_else: :check_for_unless_with_else!,
      deprecated_random_module: :check_for_deprecated_random_module!,
      debug_functions: :check_for_debug_functions!,
      last_line_assignment: :check_for_last_line_assignment!,
      function_name_snake_case: :check_function_names!,
      variable_name_snake_case: :check_variable_names!,
      module_attribute_name_snake_case: :check_module_attribute_names!,
      module_pascal_case: :check_module_names!,
      boolean_function_names: :check_boolean_function_names!,
      function_annotation_order: :check_function_annotation_order!,
      indentation: :check_indentation!,
      boilerplate_comment: :check_for_boilerplate_comment!,
      todo_comment: :check_for_todo_comment!,
      no_rescue: :check_for_rescue!
    }.freeze

    # A capture can stand in for an anonymous function that passes its
    # arguments straight on, in the same order.
    # fn x -> String.upcase(x) end  ->  &String.upcase/1
    # &String.upcase(&1)  ->  &String.upcase/1
    ANONYMOUS_FUNCTIONS = {
      "fn {{a}} -> {{f}}({{a}}) end" => %w[a],
      "fn {{a}}, {{b}} -> {{f}}({{a}}, {{b}}) end" => %w[a b],
      "fn {{a}}, {{b}}, {{c}} -> {{f}}({{a}}, {{b}}, {{c}}) end" => %w[a b c],
      "&{{f}}(&1)" => 1,
      "&{{f}}(&1, &2)" => 2,
      "&{{f}}(&1, &2, &3)" => 3
    }.freeze

    # Each `@doc`, `@spec` and definition at the start of a line, with the
    # name of the function for a `@spec` or a definition.
    ANNOTATION = /^[ \t]*(?:(@doc)\b|@spec\s+([a-z_]\w*[?!]?)|(?:#{DEFINITIONS.join('|')})\s+([a-z_]\w*[?!]?))/

    # The orders of `@doc`, `@spec` and the definition that a function can
    # have, after repeats are removed. A `@doc` on its own gets a compiler
    # warning, so it needs no comment here.
    ANNOTATION_ORDERS = [%i[doc], %i[def], %i[spec def], %i[doc def], %i[doc spec def]].freeze

    ### Guards ###

    # Each guard turns on one of the checks below for the exercise. The
    # checks run before the exercise's `call`.
    class << self
      # A comment if one of the named functions, with the helpers it calls,
      # doesn't call every one of the functions.
      #   guard_calls! "rank_range", in: "ranks", comment: "elixir.chessboard.function_reuse"
      def guard_calls!(*functions, comment:, type: :actionable, **where)
        guards << [:check_calls!, functions, where.fetch(:in), comment, type]
      end

      # A comment if a clause of the named function ends with one of the codes.
      #   guard_avoids_ending_with! ":ok", in: "close_log", comment: "elixir.newsletter.close_log_returns_implicitly"
      def guard_avoids_ending_with!(*codes, comment:, type: :actionable, **where)
        guards << [:check_avoids_ending_with!, codes, where.fetch(:in), comment, type]
      end

      # A comment if a module defines one of the callbacks without one of
      # the `@impl` codes on any of its clauses. The module named in `skip`,
      # such as the behaviour itself, doesn't count.
      #   guard_impl! "init", impl: ["@impl GenServer", "@impl true"], comment: "elixir.take-a-number-deluxe.annotate_impl_genserver"
      def guard_impl!(*callbacks, impl:, comment:, type: :actionable, skip: nil)
        guards << [:check_impl!, callbacks, Array(impl), skip, comment, type]
      end

      # Turn on every common check, apart from those named in `except`, such
      # as `except: %i[no_rescue]`.
      def guard_common_checks!(except: [])
        COMMON_CHECKS.each { |name, check| guards << [check] unless except.include?(name) }
      end
    end

    private
    # The analyzer gave each comment once, so a check that finds the same
    # thing twice, such as a missing `MapSet.member?` and `MapSet.put`,
    # gives one comment.
    def comment!(type, key, **params)
      super unless comments.any? { |comment| comment[:comment] == key && comment.fetch(:params, {}) == params }
    end

    ### Guard checks ###

    def check_calls!(functions, names, key, type)
      missing = Array(names).filter_map { |name| function_named(name) }.any? do |function|
        functions.any? { |called| leaves(function).none? { |leaf| leaf.text == called } }
      end
      comment!(type, key) if missing
    end

    def check_avoids_ending_with!(codes, name, key, type)
      comment!(type, key) if definitions_named(name).any? { |clause| matches?(last_expression(clause), *codes) }
    end

    def check_impl!(callbacks, impls, skip, key, type)
      missing = modules.any? do |name, clauses|
        next false if name == skip

        callbacks.any? do |callback|
          named = clauses.select { |clause| function_name(clause) == callback }
          named.any? && named.none? { |clause| clause.children.any? { |child| matches?(child, *impls) } }
        end
      end
      comment!(type, key) if missing
    end

    ### Common checks ###

    def check_for_function_capture!
      ANONYMOUS_FUNCTIONS.each do |code, arguments|
        bindings = all_matches(tree, [code], {}).map { |node| match(node, code) }.find { |found| function?(found["f"]) }
        next unless bindings

        name = text_of(bindings["f"])
        if arguments.is_a?(Array)
          names = arguments.map { |argument| text_of(bindings[argument]) }.join(", ")
          actual = "fn #{names} -> #{name}(#{names}) end"
          arity = arguments.size
        else
          actual = "&#{name}(#{(1..arguments).map { |index| "&#{index}" }.join(', ')})"
          arity = arguments
        end
        return informative!("elixir.solution.use_function_capture", expected: "&#{name}/#{arity}", actual:)
      end
    end

    # A named function, such as `f` or `String.upcase`, and not a variable
    # holding a function, such as `f.(x)`.
    def function?(node) = node.type == "identifier" || (node.type == "dot" && node[:right]&.type == "identifier")

    # [x] ++ list  ->  [x | list]
    def check_for_list_prepend_head!
      informative!("elixir.solution.list_prepend_head") if contains?(tree, "[{{_}}] ++ {{_}}")
    end

    def check_for_raised_function_clause_error!
      raised = contains?(tree, "raise FunctionClauseError", "raise FunctionClauseError, {{_}}", "raise %FunctionClauseError{{{...}}}")
      actionable!("elixir.solution.raise_fn_clause_error") if raised
    end

    def check_for_unless_with_else!
      informative!("elixir.solution.unless_with_else") if contains?(tree, "unless {{_}} do {{...}} else {{_}}; {{...}} end")
    end

    # Erlang's `:random` module is deprecated in favour of `:rand`.
    def check_for_deprecated_random_module!
      actionable!("elixir.solution.deprecated_random_module") if contains?(tree, ":random.{{_}}")
    end

    def check_for_debug_functions!
      informative!("elixir.solution.debug_functions") if contains?(tree, "IO.inspect", "dbg({{...}})")
    end

    # A function gives the value of its last expression, so an assignment
    # there binds a name that is never used.
    def check_for_last_line_assignment!
      assigns = all_functions.any? { |definition| assignment?(last_expression(definition)) }
      informative!("elixir.solution.last_line_assignment") if assigns
    end

    def assignment?(node) = node&.type == "binary_operator" && node[:operator]&.text == "="

    def check_function_names!
      name = all_functions.map { |definition| function_name(definition) }.compact.find { |found| underscore(found) != found }
      actionable!("elixir.solution.function_name_snake_case", expected: underscore(name), actual: name) if name
    end

    def check_variable_names!
      names = []
      tree.each_descendant { |node| names << node.named_children.first.text if node.type == "variable" }
      name = names.find { |found| variable_case(found) != found }
      actionable!("elixir.solution.variable_name_snake_case", expected: variable_case(name), actual: name) if name
    end

    def variable_case(name) = underscore(name).squeeze("_")

    def check_module_attribute_names!
      name = attribute_names.find { |found| underscore(found) != found }
      actionable!("elixir.solution.module_attribute_name_snake_case", expected: underscore(name), actual: name) if name
    end

    # The name of each attribute that is set or read, such as `limit` in
    # `@limit 3` and `@limit`.
    def attribute_names
      names = []
      tree.each_descendant do |node|
        if node.type == "attribute"
          names << node.named_children.first.text
        elsif node.type == "unary_operator" && node[:operator]&.text == "@" && node[:operand]&.type == "call"
          names << node[:operand][:target]&.text
        end
      end
      names.compact
    end

    def check_module_names!
      parts = module_names.find { |name| name.any? { |part| camelize(part) != part } }
      return unless parts

      actionable!("elixir.solution.module_pascal_case", expected: parts.map { |part| camelize(part) }.join("."),
                                                       actual: parts.join("."))
    end

    # A function name starts with `is_` only in a guard, and ends with `?`
    # only in a function. A macro can be used in a guard, so it can have one
    # or the other, but not both. Each kind of definition gets a comment on
    # its first wrong name.
    #
    # def is_even?(n)  ->  def even?(n)
    # defguard is_even?(n)  ->  defguard is_even(n)
    # defmacro is_even?(n)  ->  defmacro even?(n) or defmacro is_even(n)
    def check_boolean_function_names!
      wrong = all_functions.filter_map { |definition| (name = function_name(definition)) && [definition[:target].text, name] }
      functions = wrong.find { |op, name| %w[def defp].include?(op) && name.start_with?("is_") }
      guards = wrong.find { |op, name| op.start_with?("defguard") && name.end_with?("?") }
      macros = wrong.find { |op, name| op.start_with?("defmacro") && name.start_with?("is_") && name.end_with?("?") }

      if functions
        op, name = functions
        actionable!("elixir.solution.def_with_is", expected: "#{op} #{bare(name)}?", actual: "#{op} #{name}")
      end
      if guards
        op, name = guards
        actionable!("elixir.solution.defguard_with_question_mark", expected: "#{op} is_#{bare(name)}", actual: "#{op} #{name}")
      end
      return unless macros

      op, name = macros
      actionable!("elixir.solution.defmacro_with_is_and_question_mark",
                  actual: "#{op} #{name}", option1: "#{op} #{name.delete_prefix('is_')}", option2: "#{op} #{name.delete_suffix('?')}")
    end

    def bare(name) = name.sub(/\A(is_)+/, "").delete_suffix("?")

    # Read the order from the source, because Normalise moves each `@spec`
    # into the function after it. Group the annotations and clauses of each
    # function, and count a `@doc` with the function after it:
    #
    #   @spec count(list) :: integer
    #   @doc "Counts the items."
    #   def count(list)
    def check_function_annotation_order!
      wrong = annotation_groups.any? { |group| !ANNOTATION_ORDERS.include?(group[:order].uniq) }
      informative!("elixir.solution.function_annotation_order") if wrong
    end

    def annotation_groups
      groups = []
      source.scan(ANNOTATION) do |doc, spec_name, def_name|
        name = spec_name || def_name
        kind = (:doc if doc) || (:spec if spec_name) || :def
        last = groups.last
        if doc || last.nil? || (last[:name] && last[:name] != name)
          groups << { name:, order: [kind] }
        else
          last[:name] ||= name
          last[:order] << kind
        end
      end
      groups.each_with_object([]) do |group, merged|
        if merged.any? && (group[:name].nil? || group[:name] == merged.last[:name])
          merged.last[:order].concat(group[:order])
        else
          merged << group
        end
      end
    end

    def check_indentation!
      informative!("elixir.solution.indentation") if source.match?(/^ *\t/)
    end

    def check_for_boilerplate_comment!
      boilerplate = code_comments.any? { |comment| comment.match?(/\A#\s*Please (implement|define) /i) }
      actionable!("elixir.solution.boilerplate_comment") if boilerplate
    end

    def check_for_todo_comment!
      informative!("elixir.solution.todo_comment") if code_comments.any? { |comment| comment.match?(/\A#\s*(TODO|FIXME)\b/i) }
    end

    # A solution that passes its tests can use the functions that return
    # `{:ok, value}` or `{:error, reason}`, in place of rescuing exceptions.
    def check_for_rescue!
      rescues = false
      tree.each_descendant { |node| rescues ||= node.type == "rescue_block" }
      essential!("elixir.solution.no_rescue") if rescues
    end

    ### Questions ###

    memoize
    def all_functions
      found = []
      tree.each_descendant { |node| found << node if definition?(node) }
      found
    end

    def definition?(node) = node.type == "call" && node[:target]&.type == "identifier" && DEFINITIONS.include?(node[:target].text)

    def function_name(definition) = head(definition)&.[](:target)&.text

    # The function's head, such as `area(width, height)`, without its `when`.
    def head(definition)
      head = definition.children.find { |child| child.type == "arguments" }&.named_children&.first
      head = head[:left] if head&.type == "binary_operator"
      head if head&.type == "function_head"
    end

    def arity(definition) = head(definition)&.children&.find { |child| child.type == "arguments" }&.named_children.to_a.size

    def definitions_named(name) = all_functions.select { |definition| function_name(definition) == name }

    # Every clause of the function, with every clause of each function they
    # call, and so on. A rule about a function then holds however the
    # student splits it into helpers. Normalise has moved each `@spec` and
    # `@impl` into the function after it, so leave them out, as the `::` of
    # a `@spec` isn't code in the function.
    def function_named(name)
      clauses = definitions_named(name)
      return if clauses.empty?

      found = clauses.dup
      found.each do |clause|
        leaves(clause).each do |leaf|
          definitions_named(leaf.text).each { |helper| found << helper unless found.include?(helper) }
        end
      end
      Rosetta::Engine::Node.new("definitions", found.map { |clause| without_annotations(clause) })
    end

    def without_annotations(definition)
      Rosetta::Engine::Node.new(definition.type, definition.children.reject { |child| child.type == "unary_operator" })
    end

    # Whether the clause has a `when`, such as `def f(x) when x > 0`.
    def guarded?(definition)
      first = definition.children.find { |child| child.type == "arguments" }&.named_children&.first
      first&.type == "binary_operator" && first[:operator]&.text == "when"
    end

    def body(definition) = definition.children.find { |child| child.type == "do_block" }

    # The last expression of the function's body, before any `rescue` or
    # `after`.
    def last_expression(definition) = body(definition)&.named_children&.reject { |child| child.type.end_with?("_block") }&.last

    # Each module's name, such as "DancingDots.Flicker", with the definitions
    # directly inside it.
    def modules
      found = []
      tree.each_descendant do |node|
        name = node.children.find { |child| child.type == "arguments" }&.named_children&.first if node.type == "call"
        next unless name&.type == "module_name"

        definitions = node.children.find { |child| child.type == "module_body" }&.children.to_a.select { |child| definition?(child) }
        found << [name.named_children.map(&:text).join("."), definitions]
      end
      found
    end

    # The parts of each module's name, such as ["DancingDots", "Flicker"].
    def module_names
      found = []
      tree.each_descendant { |node| found << node.named_children.map(&:text) if node.type == "module_name" }
      found
    end

    # isFast?  ->  is_fast?
    def underscore(name) = name.gsub(/([A-Z]+)([A-Z][a-z])/, '\1_\2').gsub(/([a-z\d])([A-Z])/, '\1_\2').downcase

    # Fast_car  ->  FastCar
    def camelize(name) = name.split("_").map { |part| part[0].to_s.upcase + part[1..].to_s }.join
  end
end
