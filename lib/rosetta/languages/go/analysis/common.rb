# docs/analysis.md defines the helpers in this file.
module Rosetta::Languages::Go::Analysis
  class Common < Rosetta::Engine::ExerciseAnalysis
    ### Guards ###

    # Each guard turns on one of Go's general checks for the exercise. The
    # checks run before the exercise's `call`.
    class << self
      # errors.New("")
      def guard_omitted_error_message! = guard_avoids!('errors.New("")', comment: "go.general.omitted_error_message")

      # fmt.Errorf("lengths differ"), which needs no formatting.
      def guard_errorf_without_parameter! = guard_avoids!("fmt.Errorf({{_}})", comment: "go.general.fmt_errorf_without_parameter")

      # func (e LengthError) Error() string { ... }
      def guard_custom_error!
        guard_avoids!("func ({{...}}) Error() string { {{...}} }", comment: "go.general.custom_error_created", type: :informative)
      end

      # strings.Compare(a, b) == 0
      def guard_strings_compare! = guard_avoids!("strings.Compare({{...}})", comment: "go.general.strings_compare_used")

      # strings.TrimSpace(name)
      def guard_trim_space!
        guard_avoids!("strings.TrimSpace({{...}})", comment: "go.general.strings_trim_space_used", type: :informative)
      end

      # A length can't be below zero, so `len(a) <= 0` means `len(a) == 0`.
      def guard_impossible_length!
        guard_avoids!("len({{_}}) <= 0", "len({{_}}) < 1", "0 >= len({{_}})", "1 > len({{_}})",
                      comment: "go.general.length_smaller_zero_impossible")
      end

      def guard_string_length_check! = guards << [:check_string_length!]
      def guard_variable_assignment! = guards << [:check_variable_assignment!]
      def guard_extra_variable! = guards << [:check_extra_variable!]
    end

    private
    ### Checks ###

    STRING_LENGTH_CHECKS = ["len({{x}}) == 0", "len({{x}}) != 0", "len({{x}}) > 0", "len({{x}}) >= 1",
                            "0 == len({{x}})", "0 != len({{x}})", "0 < len({{x}})", "1 <= len({{x}})"].freeze

    # `name == ""` says more plainly than `len(name) == 0` that a string is
    # empty. Only a parameter declared as a `string` counts, because the
    # analysis doesn't know the type of anything else.
    def check_string_length!
      all_functions.each do |function|
        string_parameters(function).each do |name|
          next unless contains?(body(function), *STRING_LENGTH_CHECKS, bindings: { "x" => name })

          actionable!("go.general.taking_length_of_string_to_check_empty", name:)
        end
      end
    end

    # A variable declared with `var` and given a value straight away can
    # get the value when it's declared:
    #   var count int
    #   count = len(a)
    def check_variable_assignment!
      each_pair_of_statements do |first, second|
        declared = match(first, "var {{x}} {{_}}", "var {{x}} = {{_}}", "var {{x}} {{_}} = {{_}}")
        assigned = declared && match(second, "{{x}} = {{value}}", bindings: declared)
        next unless assigned && !contains?(assigned["value"], "{{x}}", bindings: declared)

        actionable!("go.general.use_variable_assignment", name: declared["x"])
      end
    end

    # A variable returned straight after its declaration can be left out:
    #   greeting := fmt.Sprintf("One for %s, one for me.", name)
    #   return greeting
    def check_extra_variable!
      each_pair_of_statements do |first, second|
        declared = match(first, "{{x}} := {{_}}", "var {{x}} = {{_}}", "var {{x}} {{_}} = {{_}}")
        next unless declared && matches?(second, "return {{x}}", bindings: declared)

        actionable!("go.general.remove_extra_variable", name: declared["x"])
      end
    end

    ### Questions ###

    def all_functions = nodes_of_type(tree, "function_declaration", "method_declaration")

    def function_name(function) = function[:name]&.text

    def body(function) = function&.[](:body)

    # The names of the function's parameters declared as `string`, such as
    # `a` and `b` in `func Distance(a, b string) (int, error)`.
    def string_parameters(function)
      declarations = function[:parameters]&.children.to_a.select { |parameter| parameter[:type]&.text == "string" }
      declarations.flat_map { |declaration| declaration[:name]&.children.to_a }
    end

    def nodes_of_type(node, *types)
      found = []
      node&.each_descendant { |descendant| found << descendant if types.include?(descendant.type) }
      found
    end

    # The text of each string literal inside the node, without its quotes.
    def strings_in(node) = nodes_of_type(node, "literal").map(&:text)

    # Each statement with the statement after it, in every block.
    def each_pair_of_statements(&)
      nodes_of_type(tree, "statement_list").each { |list| list.children.each_cons(2, &) }
    end
  end
end
