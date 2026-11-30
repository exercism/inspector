# Returns the type of an expression in the analysis's tree, such as
# "string", or nil if the solution's code doesn't state it. Rosetta has no
# type checker, so this command only knows the types written in the
# solution:
#
#   "One for " + name   ->  "string", whatever `name` is
#   name                ->  "string", if `name` is declared `string`
#   count.ToString()    ->  "string"
#   name.Trim()         ->  nil, because the solution doesn't declare Trim
#
# A check that uses it gives no comment when the type is nil, so a type it
# can't find leads to a missed comment, never a wrong one.
module Rosetta::Languages::CSharp::Analysis
  class TypeOf
    include Mandate

    # `seen` holds the declarations already being followed, so a `var`
    # that refers to itself gives nil.
    initialize_with :tree, :expression, seen: []

    STRINGS = ["literal", "string_literal", "interpolated_string_expression", "raw_string_literal"].freeze

    def call
      case expression.type
      when *STRINGS then "string"
      when "parenthesized_expression" then type_of(expression.named_children.first)
      when "binary_expression" then concatenation
      when "identifier" then declared_type(FindDeclarations.(tree, expression))
      when "member_access_expression" then member(expression, called: false)
      when "invocation_expression" then invocation
      end
    end

    private
    # In C#, a `+` with a string on either side joins strings, whatever the
    # other side is.
    # "Count: " + count  ->  "string"
    def concatenation
      return unless expression[:operator]&.type == "+"

      "string" if [expression[:left], expression[:right]].any? { |side| type_of(side) == "string" }
    end

    def invocation
      function = expression[:function]
      return "string" if to_string?(function)

      case function&.type
      when "identifier" then declared_type(FindDeclarations.(tree, function, called: true))
      when "member_access_expression" then member(function, called: true)
      end
    end

    # Every type has a ToString that returns a string.
    def to_string?(function)
      name = function&.type == "member_access_expression" ? function[:name] : function
      name&.type == "identifier" && name.text == "ToString"
    end

    # A member of a type in the solution, such as `Greeting.Name` or
    # `Greeting.Speak()` for a class called Greeting. A member of anything
    # else, such as a variable, gives nil.
    def member(access, called:)
      receiver = access[:expression]
      name = access[:name]
      return unless receiver&.type == "identifier" && name&.type == "identifier"
      return if FindDeclarations.(tree, receiver).any?

      type = solution_type(receiver.text)
      declared_type(FindDeclarations.(tree, name, called:, member_of: type)) if type
    end

    def solution_type(name)
      tree.each_descendant do |node|
        return node if FindDeclarations::TYPES.include?(node.type) && node[:name]&.text == name
      end
      nil
    end

    # The type given by every declaration, or nil if they don't all give
    # the same one.
    def declared_type(declarations)
      types = declarations.map { |declaration| type_declared_by(declaration) }.uniq
      types.first if types.one?
    end

    # string name, string Name { get; }, string Speak()  ->  "string"
    def type_declared_by(declaration)
      case declaration.type
      when "variable_declarator" then variable_type(declaration)
      when "method_declaration" then type_name(declaration[:returns])
      when "parameter", "property_declaration", "local_function_statement", "foreach_statement",
           "declaration_pattern", "declaration_expression", "catch_declaration"
        type_name(declaration[:type])
      end
    end

    # A `var` has the type of its value.
    # var text = "One for " + name;  ->  "string"
    def variable_type(declarator)
      declared = declarator_type(declarator)
      return type_name(declared) unless declared&.type == "implicit_type"
      return if seen.any? { |other| other.equal?(declarator) }

      equals = declarator.children.index { |child| child.type == "=" }
      value = equals && declarator.children[equals + 1]
      value && TypeOf.(tree, value, seen: seen + [declarator])
    end

    # The type at the start of the declaration that holds the declarator,
    # such as `string` in `string first = "a", second = "b";`.
    def declarator_type(declarator)
      tree.each_descendant do |node|
        return node[:type] if node.type == "variable_declaration" && node.children.any? { |child| child.equal?(declarator) }
      end
      nil
    end

    # string, String, System.String and string?  ->  "string"
    def type_name(type)
      case type&.type
      when "nullable_type" then type_name(type[:type])
      when "predefined_type" then type.text
      when "identifier" then type.text == "String" ? "string" : type.text
      when "qualified_name" then "string" if type[:qualifier]&.text == "System" && type[:name]&.text == "String"
      end
    end

    def type_of(node) = node && TypeOf.(tree, node, seen:)
  end
end
