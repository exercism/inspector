# docs/analysis.md defines the helpers in this file.
module Rosetta::Languages::CSharp::Analysis
  class Common < Rosetta::Engine::ExerciseAnalysis
    ### Guards ###

    # Each guard turns on one of the checks below for the exercise. The
    # checks run before the exercise's `call`.
    class << self
      def guard_expression_bodied_members! = guards << [:check_for_methods_that_only_return!]
      def guard_main_method! = guards << [:check_for_main_method!]
      def guard_assign_and_return! = guards << [:check_for_assign_and_return!]
      def guard_property_initializers! = guards << [:check_for_constructors_that_set_default_values!]
      def guard_private_fields! = guards << [:check_for_fields_that_are_not_private!]
      def guard_auto_properties!(*names) = guards << [:check_for_properties_with_bodies!, names]
      def guard_getter_only!(*names) = guards << [:check_for_properties_with_setters!, names]
      def guard_string_concatenation! = guards << [:check_for_string_concatenation!]

      # The tests only read what a method returns, so a solution can drop
      # any output that it writes.
      def guard_console_output!
        guard_avoids! "Console.Write({{...}})", "Console.WriteLine({{...}})",
                      "Console.Out.Write({{...}})", "Console.Out.WriteLine({{...}})",
                      "Console.Error.Write({{...}})", "Console.Error.WriteLine({{...}})",
                      comment: "csharp.general.do_not_write_to_console"
      end

      # string.Format("One for {0}", name)
      def guard_string_format!
        guard_avoids! "string.Format({{_}}, {{...}})", "String.Format({{_}}, {{...}})",
                      comment: "csharp.general.use_string_interpolation_not_string_format"
      end

      # name == null ? "you" : name
      def guard_null_check!
        guard_avoids! "{{x}} == null ? {{_}} : {{x}}", "null == {{x}} ? {{_}} : {{x}}",
                      "{{x}} != null ? {{x}} : {{_}}", "null != {{x}} ? {{x}} : {{_}}",
                      "{{x}} is null ? {{_}} : {{x}}", "{{x}} is not null ? {{x}} : {{_}}",
                      comment: "csharp.general.use_null_coalescing_operator_not_null_check"
      end

      # Turn on every check that applies to any C# exercise.
      def guard_general_idioms!
        guard_expression_bodied_members!
        guard_main_method!
        guard_assign_and_return!
        guard_console_output!
        guard_string_format!
        guard_string_concatenation!
        guard_null_check!
        guard_property_initializers!
      end
    end

    private
    ### Checks ###

    # A `+` joins strings if both its sides are strings (see TypeOf).
    # "One for " + name  ->  $"One for {name}"
    def check_for_string_concatenation!
      found = false
      each_of_type(tree, "binary_expression") { |sum| found ||= joins_strings?(sum) }
      informative!("csharp.general.use_string_interpolation_not_string_concatenation") if found
    end

    # int Twice(int x) { return x * 2; }  ->  int Twice(int x) => x * 2;
    def check_for_methods_that_only_return!
      all_functions.each do |method|
        body = method[:body]
        next unless body&.type == "block" && body.children.one? && body.children.first.type == "return_statement"

        informative!("csharp.general.use_expression_bodied_member", name: function_name(method))
      end
    end

    # The tests call the solution's methods, so a `Main` is only left over
    # from trying the solution out.
    def check_for_main_method!
      main = all_functions.any? { |method| function_name(method) == "Main" && modifier?(method, "static") }
      essential!("csharp.general.has_main_method") if main
    end

    # A C# pattern can't stand for any number of statements, so this check
    # reads the last two statements of each block.
    # int result = a + b; return result;  ->  return a + b;
    def check_for_assign_and_return!
      found = false
      each_of_type(tree, "block") { |block| found ||= assigns_and_returns?(block.children.last(2)) }
      actionable!("csharp.general.do_not_assign_and_return") if found
    end

    # A constructor that sets a property to a value that doesn't depend on
    # its parameters can give the property that value with an initializer.
    # public Counter() { Count = 1; }  ->  public int Count { get; set; } = 1;
    def check_for_constructors_that_set_default_values!
      each_of_type(tree, "constructor_declaration") do |constructor|
        properties = property_names(class_around(constructor))
        parameters = parameter_names(constructor)
        each_of_type(constructor[:body], "assignment_expression") do |assignment|
          property = assignment[:left]
          next unless property&.type == "identifier" && properties.include?(property.text)
          next if names_in(assignment[:right]).intersect?(parameters)

          actionable!("csharp.general.property_better_use_initializer", name: property.text)
        end
      end
    end

    def check_for_fields_that_are_not_private!
      each_of_type(tree, "field_declaration") do |field|
        next if modifier?(field, "private")

        actionable!("csharp.general.use_private_visibility", name: names_declared_by(field).first)
      end
    end

    # public int Precision { get { return precision; } }  ->  public int Precision { get; }
    def check_for_properties_with_bodies!(names)
      properties(names).each do |property|
        next unless accessors(property).any? { |accessor| accessor[:body] }

        actionable!("csharp.general.property_is_not_auto_property", name: property[:name].text)
      end
    end

    # The constructor can set a property with only a getter, so the property
    # needs no setter.
    # public int Precision { get; set; }  ->  public int Precision { get; }
    def check_for_properties_with_setters!(names)
      properties(names).each do |property|
        next if accessors(property).any? { |accessor| accessor[:body] }
        next unless accessors(property).any? { |accessor| accessor[:name]&.text == "set" }

        actionable!("csharp.general.property_use_getter_only", name: property[:name].text)
      end
    end

    ### Questions ###

    def all_functions
      found = []
      each_of_type(tree, "method_declaration") { |method| found << method }
      found
    end

    def function_name(method) = method[:name]&.text

    # The methods with this name in the class with this name.
    def methods_in(class_name, name)
      type = find_type(class_name)
      all_functions.select { |method| function_name(method) == name && class_around(method).equal?(type) }
    end

    def find_type(name)
      each_of_type(tree, "class_declaration") { |type| return type if type[:name]&.text == name }
      nil
    end

    def parameters(method) = method[:parameters]&.named_children.to_a
    def parameter_names(method) = parameters(method).filter_map { |parameter| parameter[:name]&.text }

    # The parameter's default value, the node after its `=`.
    def default_value(parameter)
      equals = parameter.children.index { |child| child.type == "=" }
      equals && parameter.children[equals + 1]
    end

    def modifier?(node, keyword) = modifiers(node).include?(keyword)
    def modifiers(node) = node.children.select { |child| child.type == "modifier" }.flat_map { |word| word.children.map(&:type) }

    def properties(names)
      found = []
      each_of_type(tree, "property_declaration") { |property| found << property if names.include?(property[:name]&.text) }
      found
    end

    def property_names(type)
      names = []
      each_of_type(type, "property_declaration") { |property| names << property[:name].text }
      names
    end

    def accessors(property) = property[:accessors]&.named_children.to_a

    def names_declared_by(declaration)
      names = []

      # A tuple such as `var (row, column) = ...` has no single name.
      each_of_type(declaration, "variable_declarator") do |declarator|
        names << declarator[:name].text if declarator[:name]
      end
      names
    end

    # Whether the statements declare one variable and then return it.
    def assigns_and_returns?(statements)
      declaration, returned = statements
      return false unless statements.size == 2
      return false unless declaration.type == "local_declaration_statement" && returned.type == "return_statement"

      names = names_declared_by(declaration)
      value = returned.named_children
      names.one? && value.one? && value.first.type == "identifier" && value.first.text == names.first
    end

    def joins_strings?(sum)
      sum[:operator]&.type == "+" && [sum[:left], sum[:right]].all? { |side| side && TypeOf.(tree, side) == "string" }
    end

    def names_in(node) = leaves(node).select { |leaf| leaf.type == "identifier" }.map(&:text)

    def class_around(node)
      found = nil
      each_of_type(tree, "class_declaration") { |type| found = type if inside?(node, type) }
      found
    end

    def each_of_type(node, type, &)
      node&.each_descendant { |descendant| yield descendant if descendant.type == type }
    end
  end
end
