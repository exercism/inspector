module Rosetta::Languages::Go::Analysis
  # Works out an expression's type from what the code states, given the
  # type of each variable (see VariableTypes). If it can't tell, the type is
  # nil, and a check that asks about it stays quiet.
  #   "a"         ->  "string"
  #   []rune(a)   ->  "[]rune"
  #   a[i]        ->  "byte", where a is a string
  #   byte(r)     ->  "byte"
  #   f(a)        ->  nil
  class TypeOf
    include Mandate

    initialize_with :node, :variables

    LITERALS = {
      "literal" => "string",
      "interpreted_string_literal" => "string",
      "raw_string_literal" => "string",
      "rune_literal" => "rune",
      "int_literal" => "int",
      "float_literal" => "float64",
      "true" => "bool",
      "false" => "bool"
    }.freeze

    CONVERSIONS = ["string", "byte", "rune", "int", "int64", "float64", "uint8", "int32", "bool"].freeze

    RETURNS = {
      "len" => "int",
      "strings.Split" => "[]string",
      "strings.Fields" => "[]string",
      "strings.ToLower" => "string",
      "strings.ToUpper" => "string",
      "strings.TrimSpace" => "string",
      "strings.Join" => "string",
      "strings.Repeat" => "string",
      "strings.ReplaceAll" => "string",
      "strconv.Itoa" => "string",
      "fmt.Sprintf" => "string",
      "fmt.Sprint" => "string",
      "unicode.ToLower" => "rune",
      "unicode.ToUpper" => "rune",
      "utf8.RuneCountInString" => "int"
    }.freeze

    COMPARISONS = ["==", "!=", "<", "<=", ">", ">=", "&&", "||"].freeze

    def call
      return unless node

      LITERALS.fetch(node.type) do
        case node.type
        when "identifier" then variables[node.text]
        when "type_conversion_expression", "composite_literal" then TypeName.(node[:type])
        when "call_expression" then call_type
        when "index_expression" then index_type
        when "slice_expression" then slice_type
        when "binary_expression" then binary_type
        end
      end
    end

    private
    # make(map[int]string)  ->  "map[int]string"
    # rune(b[i])  ->  "rune"
    # strings.Split(s, "")  ->  "[]string"
    def call_type
      name = function_name
      arguments = node[:arguments]&.named_children.to_a
      return TypeName.(arguments.first) if name == "make"
      return TypeName::ALIASES.fetch(name, name) if CONVERSIONS.include?(name) && arguments.one?

      RETURNS[name]
    end

    def function_name
      function = node[:function]
      return function.text if function.type == "identifier"
      return unless function.type == "selector_expression" && function[:operand].type == "identifier"

      "#{function[:operand].text}.#{function[:field].text}"
    end

    # Indexing a string gives a byte, and indexing a slice or a map gives
    # its value.
    def index_type
      operand = type_of(node[:operand])
      return "byte" if operand == "string"

      operand && RangeTypes.(operand)&.last
    end

    # a[1:]  ->  "string", where a is a string
    def slice_type
      operand = type_of(node[:operand])
      return operand if operand == "string" || operand&.start_with?("[]")

      operand&.match(/\A\[\d+\](.+)\z/) { |found| "[]#{found[1]}" }
    end

    # a + b gives the type of both sides, if they have the same type.
    def binary_type
      return "bool" if COMPARISONS.include?(node[:operator]&.type)

      left = type_of(node[:left])
      left if left == type_of(node[:right])
    end

    def type_of(expression) = TypeOf.(expression, variables)
  end
end
