# docs/analysis.md defines the helpers in this file.
module Rosetta::Languages::JavaScript::Analysis
  class Common < Rosetta::Engine::ExerciseAnalysis
    # A function can be a declaration, or a function given to a variable.
    # function area(width) { ... }
    # const area = (width) => ...
    # const area = function (width) { ... }
    DECLARATIONS = %w[function_declaration generator_function_declaration method_definition].freeze
    FUNCTION_VALUES = %w[arrow_function function_expression generator_function].freeze

    # `for_in_statement` holds both `for...in` and `for...of`.
    LOOPS = %w[for_statement for_in_statement].freeze

    # The stubs throw an error with one of these messages, for the student
    # to replace with the solution.
    STUB_MESSAGES = /Please implement|Remove this line and implement|Implement the|Remove this statement and implement/

    ### Guards ###

    # Each guard turns on one of the checks below for the exercise. The
    # checks run before the exercise's `call`.
    class << self
      # The start of every comment key, such as "javascript" in
      # "javascript.general.prefer_strict_equality".
      def track = "javascript"

      # A comment if one of the named functions, or with no `in:` any
      # function, contains an `if`.
      #   guard_avoids_if! in: "needsLicense", comment: "javascript.vehicle-purchase.unnecessary_if_statement"
      def guard_avoids_if!(comment:, type: :actionable, **where)
        guards << [:check_avoids_types!, %w[if_statement], where[:in], comment, type]
      end

      # A comment if one of the named functions still has the stub's
      # `throw`, such as after its `return`.
      def guard_stub_throw!(*names) = guards << [:check_for_stub_throw!, names]

      # A tip if an `export { }` list exports the named function, which
      # quotes the function's outline as `method.signature`.
      #   guard_export_inline! "gigasecond", comment: "javascript.gigasecond.export_inline"
      def guard_export_inline!(name, comment:) = guards << [:check_for_function_in_export_list!, name, comment]
    end

    private
    ### Checks ###

    def check_avoids_types!(types, names, key, type)
      comment!(type, key) if scopes(names, functions: true).any? { |scope| contains_type?(scope, *types) }
    end

    # With no names, it checks every function.
    def check_for_stub_throw!(names)
      functions = names.empty? ? all_functions : names.map { |name| function_named(name) }
      essential!("#{track}.general.remove_stub_throw") if functions.any? { |function| stub_throw?(function) }
    end

    def check_for_function_in_export_list!(name, key)
      function = function_named(name)
      outline = function && outline(function)
      informative!(key, "method.signature": outline) if outline && exported_in_list?(name)
    end

    ### Questions ###

    def track = self.class.track

    def all_functions
      found = []
      tree.each_descendant { |node| found << node if function?(node) }
      found
    end

    def function_name(function) = function[:name]&.text

    # The function itself, which is the value of a variable such as
    # `const area = (width) => ...`.
    def definition(function) = function.type == "variable_declarator" ? function[:value] : function

    def body(function) = function && definition(function)[:body]

    # Each of the function's parameters. An arrow function with one name as
    # its parameter has no list.
    def parameters(function)
      return [] unless function

      definition = definition(function)
      definition[:parameters]&.named_children || [definition[:parameter]].compact
    end

    # The name of the parameter, such as `name` in `name = "you"` or `...names`.
    def parameter_name(parameter)
      case parameter&.type
      when "identifier" then parameter
      when "assignment_pattern" then parameter_name(parameter[:left])
      when "rest_pattern" then parameter_name(parameter.named_children.first)
      end
    end

    def rest_parameter?(parameter) = parameter&.type == "rest_pattern"

    # The first parameter's name, as bindings for a pattern's `{{parameter}}`.
    def parameter_bindings(function)
      name = parameter_name(parameters(function).first)
      name && { "parameter" => name }
    end

    def contains_type?(node, *types) = !find_type(node, *types).nil?

    # The first node inside the node, or the node itself, of one of the
    # types, or nil.
    def find_type(node, *types)
      return unless node

      node.each_descendant { |descendant| return descendant if types.include?(descendant.type) }
      nil
    end

    def count_types(node, *types)
      found = 0
      node&.each_descendant { |descendant| found += 1 if types.include?(descendant.type) }
      found
    end

    # The kind of loop the node contains, as the old comments name it, or nil.
    #   items.forEach(...)  ->  ".forEach(...)"
    #   for (const item of items) { }  ->  "for(...) { }"
    def loop_in(node)
      return ".forEach(...)" if contains?(node, "{{_}}.forEach({{...}})")

      "for(...) { }" if contains_type?(node, *LOOPS)
    end

    # Whether a statement in the function's body is the stub's `throw`.
    def stub_throw?(function)
      statements = body(function)&.type == "statement_block" ? body(function).named_children : []
      statements.any? do |statement|
        message = match(statement, 'throw new Error("{{message}}")')&.fetch("message")
        message&.text&.match?(STUB_MESSAGES)
      end
    end

    # Each declaration of variables at the top of the file, exported or not,
    # with `let` or `var`, as its kind and its first variable.
    #   let GIGASECOND = 10 ** 12  ->  ["let", <the node of `GIGASECOND = 10 ** 12`>]
    def top_level_variables_not_const
      statements = tree.named_children.map { |node| node.type == "export_statement" ? node[:declaration] : node }
      statements.compact.filter_map do |statement|
        kind = statement.type == "variable_declaration" ? "var" : statement[:kind]&.text
        next unless %w[let var].include?(kind)

        declarator = statement.named_children.find { |node| node.type == "variable_declarator" }
        [kind, declarator] if declarator && !FUNCTION_VALUES.include?(declarator[:value]&.type)
      end
    end

    # Each variable declared inside the function's body.
    def local_variables(function)
      found = []
      body(function)&.each_descendant { |node| found << node if node.type == "variable_declarator" }
      found
    end

    # Whether an `export { }` list names the function or constant, which
    # could be exported where it is defined.
    #   export { gigasecond }
    def exported_in_list?(name)
      exports = tree.named_children.select { |statement| statement.type == "export_statement" }
      clauses = exports.flat_map { |statement| statement.named_children.select { |node| node.type == "export_clause" } }
      clauses.any? { |clause| clause.named_children.any? { |specifier| specifier[:name]&.text == name } }
    end

    # The declaration at the top of the file of the variable with this name,
    # exported or not.
    #   "COLORS"  ->  <the node of `const COLORS = ["black", "brown"];`>
    def declaration_of(name)
      statements = tree.named_children.map { |node| node.type == "export_statement" ? node[:declaration] : node }
      statements.compact.find do |statement|
        %w[lexical_declaration variable_declaration].include?(statement.type) &&
          statement.named_children.any? { |node| node.type == "variable_declarator" && node[:name]&.text == name }
      end
    end

    # The function's code as the student wrote it, up to the end of its
    # parameters, or nil if the function has no place in the source. A
    # function given to a variable starts at its `const`, `let` or `var`.
    #   export const area = (width) => width * 2;  ->  "const area = (width)"
    def signature(function)
      definition = definition(function)
      start = function.type == "variable_declarator" ? declaration_of(function_name(function)) : function
      ending = definition[:parameters] || definition[:parameter]
      return unless start&.span && ending&.span

      source.byteslice(start.span.begin...parameters_end(definition, ending)).rstrip
    end

    # The tree keeps an arrow function's one parameter without its
    # brackets, so the signature runs on to the `=>`.
    #   (width) => width * 2  ->  "(width)"
    def parameters_end(definition, parameters)
      return parameters.span.end unless definition.type == "arrow_function"

      source.byteindex("=>", parameters.span.end) || parameters.span.end
    end

    # The function's signature with "..." for its body, as the comments
    # about exports quote it.
    #   export const area = (width) => width * 2;  ->  "const area = (width) => ..."
    def outline(function)
      signature = signature(function)
      signature && "#{signature}#{' =>' if definition(function).type == 'arrow_function'} ..."
    end

    def function?(node)
      DECLARATIONS.include?(node.type) || (node.type == "variable_declarator" && FUNCTION_VALUES.include?(node[:value]&.type))
    end
  end
end
