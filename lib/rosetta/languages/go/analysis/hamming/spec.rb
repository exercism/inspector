# docs/analysis.md defines the helpers in this file.
# The tests call Distance with two strands of DNA, which are ASCII strings.
module Rosetta::Languages::Go::Analysis
  class Hamming < Common
    guard_omitted_error_message!
    guard_errorf_without_parameter!
    guard_custom_error!
    guard_strings_compare!
    guard_trim_space!
    guard_impossible_length!
    guard_string_length_check!
    guard_variable_assignment!
    guard_extra_variable!

    guard_avoids! "{{x}} += 1", "{{x}} = {{x}} + 1", "{{x}} = 1 + {{x}}", comment: "go.hamming.use_increase_operator"
    guard_avoids! "return", in: "Distance", comment: "go.hamming.use_of_naked_returns"
    guard_avoids! "strings.Split({{...}})", comment: "go.hamming.strings_split_used"
    guard_avoids! "error(nil)", comment: "go.hamming.defining_empty_error"
    guard_avoids! "strings.ToLower({{...}})", "strings.ToUpper({{...}})", "unicode.ToLower({{...}})", "unicode.ToUpper({{...}})",
                  comment: "go.hamming.hamming_is_case_sensitive", type: :informative

    def call
      check_for_bytes_and_runes!
      check_for_bytes_disguised_as_runes!
      check_for_lossy_conversion!
      check_for_string_conversions!
      check_for_repeated_rune_conversions!
      check_error_messages!
      check_for_error_values!
      check_for_error_without_return!
      check_for_inverted_if!
      check_for_empty_string_check!
    end

    private
    ### Checks ###

    # Each of these works because the strands are ASCII, and each comment
    # explains what happens with other characters. Ranging over a string
    # gives each rune and the byte index where it starts, and indexing a
    # string gives a byte:
    #   for i, r := range a { if r != rune(b[i]) { ... } }  mixes runes and bytes
    #   for i := range a { if a[i] != b[i] { ... } }        indexes bytes by a rune's index
    #   if a[i] != b[i] { ... }                             compares bytes
    def check_for_bytes_and_runes!
      if comparisons.any? { |comparison, function| mixes_runes_and_bytes?(comparison, function) }
        actionable!("go.hamming.mixture_of_runes_and_bytes")
      elsif indexes_bytes_by_rune_index?
        actionable!("go.hamming.rune_index_used_with_bytes")
      elsif comparisons.any? { |comparison, function| type_of(comparison[:left], function) == "byte" }
        informative!("go.hamming.comparing_bytes")
      end
    end

    # rune(a[i]) != rune(b[i]), where a and b are strings.
    def check_for_bytes_disguised_as_runes!
      disguised = comparisons.any? do |comparison, function|
        [comparison[:left], comparison[:right]].all? { |side| converts?(side, ["rune", "int32"], "byte", function) }
      end
      actionable!("go.hamming.comparing_bytes_disguised_as_runes") if disguised
    end

    # byte(r), where r is a rune.
    def check_for_lossy_conversion!
      lossy = all_functions.any? do |function|
        nodes_of_type(function, "call_expression").any? { |call| converts?(call, ["byte", "uint8"], "rune", function) }
      end
      actionable!("go.hamming.lossy_rune_to_byte_conversion") if lossy
    end

    # for i, r := range a { if string(r) != string(b[i]) { ... } }
    def check_for_string_conversions!
      loops = all_matches(tree, ["for {{...}} := range {{_}} { {{...}} }"], {})
      converts = loops.any? { |loop| all_matches(loop[:body], ["string({{_}})"], {}).size > 1 }
      actionable!("go.hamming.rune_or_byte_to_string_conversion") if converts
    end

    # []rune(a)[i] != []rune(b)[i], inside a loop.
    def check_for_repeated_rune_conversions!
      conversions = all_matches(tree, ["[]rune({{x}})"], {}).map { |conversion| text_of(match(conversion, "[]rune({{x}})")["x"]) }
      conversions.tally.each do |name, times|
        actionable!("go.hamming.minimize_slice_of_rune_conversions", name:) if times > 1
      end
    end

    # errors.New("Strands must be the same length.")
    def check_error_messages!
      messages = all_matches(tree, ["errors.New({{...}})", "fmt.Errorf({{...}})"], {}).filter_map { |call| strings_in(call).first }
      badly_written = messages.any? { |message| message.end_with?(".") || message.match?(/\A\p{Lu}\P{Lu}/) }
      actionable!("go.hamming.error_msg_not_capitalized_nor_punctuated") if badly_written
    end

    # return -1, errors.New("lengths differ")
    def check_for_error_values!
      code = "return {{value}}, {{error}}"
      returns = all_matches(body(distance), [code], {}).map { |statement| match(statement, code) }
      out_of_band = returns.any? { |values| text_of(values["error"]) != "nil" && non_zero_number?(values["value"]) }
      actionable!("go.hamming.use_zero_values_on_error_return") if out_of_band
    end

    # if len(a) != len(b) { err = errors.New("lengths differ") }
    def check_for_error_without_return!
      late = nodes_of_type(tree, "if_statement").any? do |statement|
        contains?(statement, "errors.New({{...}})", "fmt.Errorf({{...}})") && nodes_of_type(statement, "return_statement").empty?
      end
      actionable!("go.hamming.return_on_error_case") if late
    end

    # if len(a) == len(b) { for ... } else { return 0, errors.New(...) }
    def check_for_inverted_if!
      inverted = nodes_of_type(tree, "if_statement").any? do |statement|
        matches?(statement[:condition], "{{_}} == {{_}}") && contains?(statement[:consequence], "for {{...}} { {{...}} }")
      end
      actionable!("go.hamming.invert_if_for_happy_path_on_left") if inverted
    end

    # if a == "" { return 0, nil }
    def check_for_empty_string_check!
      checks = nodes_of_type(body(distance), "if_statement").any? do |statement|
        contains?(statement[:condition], '{{_}} == ""', '"" == {{_}}', "len({{_}}) == 0", "0 == len({{_}})") &&
          contains?(statement[:consequence], "return 0, nil")
      end
      actionable!("go.hamming.extra_if_strings_empty") if checks
    end

    ### Questions ###

    memoize
    def distance = function_named("Distance")

    CONVERSIONS = ["byte", "rune", "string", "uint8", "int32"].freeze

    # Each `==` and `!=` inside a loop, with the function it's in.
    memoize
    def comparisons
      all_functions.flat_map do |function|
        found = nodes_of_type(function, "for_statement").flat_map { |loop| nodes_of_type(loop[:body], "binary_expression") }
        comparisons = found.uniq.select { |comparison| ["==", "!="].include?(comparison[:operator]&.type) }
        comparisons.map { |comparison| [comparison, function] }
      end
    end

    # r != rune(b[i]), where r is a rune and b is a string.
    def mixes_runes_and_bytes?(comparison, function)
      left = character(comparison[:left], function)
      right = character(comparison[:right], function)
      left && right && left != right
    end

    # for i := range a { ... b[i] ... }, where a is a string and b is a
    # []rune or a string. Ranging over a string gives the byte index where
    # each rune starts, and ranging over a []rune gives each rune's index,
    # so the index only fits values of the same kind:
    #   for i, r := range a { if r != rb[i] { ... } }  where rb is a []rune
    #   for i := range ra { if a[i] != b[i] { ... } }  where ra is a []rune
    def indexes_bytes_by_rune_index?
      all_functions.any? do |function|
        nodes_of_type(function, "for_statement").any? do |loop|
          index, wrong = ranged_index(loop, function)
          index && nodes_of_type(loop[:body], "index_expression").any? do |indexed|
            indexed[:index]&.text == index && wrong.include?(type_of(indexed[:operand], function))
          end
        end
      end
    end

    MISFITTING_INDEXES = { "string" => ["string", "[]rune"], "[]rune" => ["string", "[]byte"], "[]byte" => ["[]rune"] }.freeze

    # The name of the index in `for i := range a` or `for i, r := range a`,
    # with the types of value it doesn't fit, if a is a string, a []rune or
    # a []byte.
    def ranged_index(loop, function)
      clause = loop.children.find { |child| child.type == "range_clause" }
      index = clause && clause[:left]&.type == "identifier_list" && clause[:left].named_children.first
      wrong = index&.type == "identifier" && MISFITTING_INDEXES[type_of(clause[:right], function)]
      [index.text, wrong] if wrong
    end

    # What a side of a comparison holds: "byte", "rune" or "string". A
    # conversion holds what it converts, so `rune(b[i])` holds a byte. A
    # constant such as 'A' takes the type of the other side, so it gives nil.
    def character(node, function)
      node = node[:arguments].named_children.first while converts?(node, CONVERSIONS, nil, function)
      return if TypeOf::LITERALS.key?(node.type)

      type = type_of(node, function)
      type if ["byte", "rune", "string"].include?(type)
    end

    # Whether the node converts a value to one of the types, such as
    # `byte(r)`, and the value has the type `from`, if one is given.
    def converts?(node, types, from, function)
      arguments = node[:arguments]&.named_children.to_a if node.type == "call_expression"
      return false unless arguments&.one? && types.include?(node[:function]&.text)

      from.nil? || type_of(arguments.first, function) == from
    end

    def non_zero_number?(node)
      node = node.children.last if node.type == "unary_expression"
      %w[int_literal float_literal].include?(node.type) && node.text.to_f != 0
    end
  end
end
