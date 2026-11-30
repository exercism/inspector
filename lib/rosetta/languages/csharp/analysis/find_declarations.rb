# Returns the declarations in the solution that a name refers to, such as
# the parameter `string name` for the `name` in `"One for " + name`. TypeOf
# uses them to find the name's type.
#
# A name refers to the locals and parameters declared around it in its
# member (its method, constructor, property or field). If it has none, the
# name refers to the fields and properties of the type around it, or of the
# type around that, and so on. With `called: true`, the name is called, as in
# `Speak()`, and refers to methods and local functions.
#
# With `member_of:`, the name refers to the members of that type, as in
# `Greeting.Name` for a class called Greeting.
#
# A name declared without a type, such as a lambda's `x` in `x => x + 1`,
# gives a declaration with no type, so TypeOf gives nil. A name declared
# nowhere in the solution, such as a base class's property, gives none.
module Rosetta::Languages::CSharp::Analysis
  class FindDeclarations
    include Mandate

    initialize_with :tree, :name, called: false, member_of: nil

    TYPES = ["class_declaration", "struct_declaration", "record_declaration", "interface_declaration"].freeze

    # The nodes whose `name` declares a local or parameter with its type.
    TYPED_LOCALS = ["parameter", "variable_declarator", "declaration_pattern", "declaration_expression",
                    "catch_declaration"].freeze

    # The nodes that declare locals without a type, such as `var (a, b)`
    # and a query's `from x in xs`.
    UNTYPED_LOCALS = ["tuple_pattern", "parenthesized_variable_designation", "var_pattern", "list_pattern",
                      "recursive_pattern", "parameter_list", "bracketed_parameter_list", "from_clause",
                      "let_clause", "join_clause", "join_into_clause", "query_continuation"].freeze

    # The nodes that limit where a local declared inside them can be used.
    SCOPES = ["block", "for_statement", "foreach_statement", "using_statement", "lambda_expression",
              "anonymous_method_expression", "local_function_statement", "catch_clause", "switch_section",
              "query_expression"].freeze

    def call
      return members(member_of) if member_of

      locals = self.locals
      return locals if locals.any?

      types_around(name).each do |type|
        found = members(type)
        return found if found.any?
      end
      []
    end

    private
    # The locals and parameters with this name whose scope holds the name.
    def locals
      region = member_around(name)
      return [] unless region

      found = []
      region.each_descendant do |node|
        next unless node.type == "identifier" && node.text == name.text

        parent = parents[node]
        declaration = local_declaration(node, parent)
        found << declaration if declaration && in_scope?(declaration, node)
      end
      found
    end

    def local_declaration(identifier, parent)
      if called
        return parent if parent.type == "local_function_statement" && parent[:name].equal?(identifier)
      elsif TYPED_LOCALS.include?(parent.type)
        return parent if parent[:name].equal?(identifier)
      elsif parent.type == "foreach_statement"
        return parent if parent[:left].equal?(identifier)
      elsif UNTYPED_LOCALS.include?(parent.type)
        return parent
      end
      nil
    end

    # Whether the name sits inside the scope of the local declared by the
    # identifier. A local function's scope is the block around it, and
    # every other local's scope is the closest scope around its name, such
    # as the `foreach` that declares it.
    def in_scope?(declaration, identifier)
      start = declaration.type == "local_function_statement" ? declaration : identifier
      scope = ancestors(start).find { |node| SCOPES.include?(node.type) } || member_around(start)
      ancestors(name).any? { |node| node.equal?(scope) }
    end

    # The fields, properties and primary constructor parameters of the type
    # with this name, or with `called: true`, its methods.
    def members(type)
      found = []
      primary_constructor = type.children.find { |child| child.type == "parameter_list" }
      primary_constructor&.named_children&.each { |parameter| found << parameter if !called && named?(parameter) }
      type[:body]&.named_children&.each do |member|
        case member.type
        when "method_declaration" then found << member if called && named?(member)
        when "property_declaration" then found << member if !called && named?(member)
        when "field_declaration"
          next if called

          member.each_descendant { |node| found << node if node.type == "variable_declarator" && named?(node) }
        end
      end
      found
    end

    def named?(declaration) = declaration[:name]&.text == name.text

    # The method, constructor, property or field that holds the node, or
    # the whole file for a top-level statement.
    def member_around(node)
      ancestors(node).each do |ancestor|
        parent = parents[ancestor]
        return tree if ancestor.type == "global_statement"
        return ancestor if parent&.type == "declaration_list"
      end
      nil
    end

    def types_around(node) = ancestors(node).select { |ancestor| TYPES.include?(ancestor.type) }

    # The node's ancestors, from its parent outwards.
    def ancestors(node)
      found = []
      while (node = parents[node])
        found << node
      end
      found
    end

    memoize
    def parents
      map = {}.compare_by_identity
      tree.each_descendant { |node| node.children.each { |child| map[child] = node } }
      map
    end
  end
end
