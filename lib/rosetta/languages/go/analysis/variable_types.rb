module Rosetta::Languages::Go::Analysis
  # Gives the type of each variable in a function, by name, from what the
  # code states. It reads the function's parameters, its `var`, `const` and
  # `:=` declarations and its `range` loops, and the file's package-level
  # `var`s and `const`s:
  #   func Distance(a, b string)  ->  a and b are "string"
  #   ra := []rune(a)             ->  ra is "[]rune"
  #   for i, r := range a         ->  i is "int" and r is "rune"
  # A name declared with two different types, such as a package-level
  # variable shadowed by a local one, or with a type it can't tell, is left
  # out, so a check that asks about it stays quiet.
  class VariableTypes
    include Mandate

    initialize_with :function, :tree

    def call
      tree.children.each { |declaration| declare_package_level(declaration) }
      function&.each_descendant { |node| declare(node) }
      types.compact
    end

    private
    memoize
    def types = {}

    def declare_package_level(declaration)
      return unless ["var_declaration", "const_declaration"].include?(declaration.type)

      declaration.children.each { |spec| declare(spec) }
    end

    def declare(node)
      case node.type
      when "parameter_declaration" then declare_all(node[:name], TypeName.(node[:type]))
      when "variadic_parameter_declaration" then declare_variadic(node)
      when "var_spec", "const_spec" then declare_spec(node)
      when "short_var_declaration" then declare_values(node[:left], node[:right])
      when "range_clause" then declare_range(node)
      when "receive_statement" then declare_all(node[:left], nil)
      when "type_switch_statement" then declare_all(node[:alias], nil)
      end
    end

    # func f(words ...string)  ->  words is "[]string"
    def declare_variadic(node)
      type = TypeName.(node[:type])
      declare_all(node[:name], type && "[]#{type}")
    end

    # var count int
    # var sounds = map[int]string{3: "Pling"}
    def declare_spec(spec)
      return declare_all(spec[:name], TypeName.(spec[:type])) if spec[:type]

      declare_values(spec[:name], spec[:value])
    end

    # a, b := "x", []rune(y)
    # A single call that gives several values, such as `n, err := f()`,
    # gives each name an unknown type.
    def declare_values(names, values)
      names = names_in(names)
      values = values&.named_children.to_a
      return names.each { |name| record(name, nil) } unless values.size == names.size

      names.zip(values).each { |name, value| record(name, TypeOf.(value, types)) }
    end

    # for i, r := range a
    def declare_range(clause)
      return unless clause[:left]&.type == "identifier_list"

      ranged = RangeTypes.(TypeOf.(clause[:right], types)) || []
      names_in(clause[:left]).each_with_index { |name, index| record(name, ranged[index]) }
    end

    def declare_all(names, type) = names_in(names).each { |name| record(name, type) }

    def names_in(list)
      return [] unless list
      return [list] if list.type == "identifier"

      list.named_children
    end

    # Record a name's type. `_` declares nothing, so it keeps its place in
    # the list and is skipped here.
    def record(name, type)
      return unless name.type == "identifier"

      text = name.text
      types[text] = types.key?(text) && types[text] != type ? nil : type
    end
  end
end
