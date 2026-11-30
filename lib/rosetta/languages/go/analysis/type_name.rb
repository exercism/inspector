module Rosetta::Languages::Go::Analysis
  # Writes a type from the tree as Go code, so the checks can compare
  # types as text:
  #   map[int]string{}  ->  "map[int]string"
  #   []rune(a)         ->  "[]rune"
  # Go reads `uint8` as `byte` and `int32` as `rune`, so they get one name
  # each. A type it can't write, such as a pointer or a function, is nil.
  class TypeName
    include Mandate

    initialize_with :node

    ALIASES = { "uint8" => "byte", "int32" => "rune" }.freeze

    def call = node && name_of(node)

    private
    def name_of(type)
      case type.type
      when "type_identifier" then ALIASES.fetch(type.text, type.text)
      when "qualified_type" then "#{type[:package].text}.#{type[:name].text}"
      when "slice_type" then wrap("[]", type[:element])
      when "array_type" then type[:length]&.type == "int_literal" ? wrap("[#{type[:length].text}]", type[:element]) : nil
      when "map_type" then map_name(type)
      end
    end

    def wrap(prefix, element)
      name = element && name_of(element)
      name && "#{prefix}#{name}"
    end

    def map_name(type)
      key = type[:key] && name_of(type[:key])
      value = type[:value] && name_of(type[:value])
      key && value && "map[#{key}]#{value}"
    end
  end
end
