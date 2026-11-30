module Rosetta::Languages::Go::Analysis
  # Gives the types of the two values that ranging over a value of the type
  # gives, or nil if the type isn't one it knows:
  #   "string"          ->  ["int", "rune"]
  #   "[]byte"          ->  ["int", "byte"]
  #   "map[int]string"  ->  ["int", "string"]
  #   "int"             ->  ["int", nil]
  # Indexing gives the second of them, apart from a string, which gives a
  # byte (see TypeOf).
  class RangeTypes
    include Mandate

    initialize_with :type

    BRACKETS = { "[" => 1, "]" => -1 }.freeze

    def call
      case type
      when "string" then ["int", "rune"]
      when "int" then ["int", nil]
      when /\A\[\d*\](.+)\z/ then ["int", Regexp.last_match(1)]
      when /\Amap\[/ then map_types
      end
    end

    private
    # Split "map[K]V" at the `]` that closes the key, which may hold
    # brackets of its own, as in "map[[2]int]string".
    def map_types
      depth = 0
      (3...type.length).each do |index|
        depth += BRACKETS.fetch(type[index], 0)
        return [type[4...index], type[(index + 1)..]] if depth.zero?
      end
      nil
    end
  end
end
