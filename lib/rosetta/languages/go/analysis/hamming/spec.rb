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

    guard_avoids! "rune({{_}}[{{_}}]) == rune({{_}}[{{_}}])", "rune({{_}}[{{_}}]) != rune({{_}}[{{_}}])",
                  comment: "go.hamming.comparing_bytes_disguised_as_runes", type: :informative
    guard_avoids! "{{x}} += 1", "{{x}} = {{x}} + 1", "{{x}} = 1 + {{x}}", comment: "go.hamming.use_increase_operator"
    guard_avoids! "return", in: "Distance", comment: "go.hamming.use_of_naked_returns"
    guard_avoids! "strings.Split({{...}})", comment: "go.hamming.strings_split_used"
    guard_avoids! "error(nil)", comment: "go.hamming.defining_empty_error"
    guard_avoids! "strings.ToLower({{...}})", "strings.ToUpper({{...}})", "unicode.ToLower({{...}})", "unicode.ToUpper({{...}})",
                  comment: "go.hamming.hamming_is_case_sensitive", type: :informative

    def call
      check_for_bytes_and_runes!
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
      if range_loops.any? { |loop| compares_rune_with_byte?(loop) }
        informative!("go.hamming.mixture_of_runes_and_bytes")
      elsif range_loops.any? { |loop| indexes_by_rune_index?(loop) }
        informative!("go.hamming.rune_index_used_with_bytes")
      elsif compares_bytes?
        informative!("go.hamming.comparing_bytes")
      end
    end

    # for _, r := range a { ... byte(r) ... }
    def check_for_lossy_conversion!
      lossy = range_loops.any? { |loop| loop["value"] && contains?(loop["body"], "byte({{value}})", bindings: loop) }
      informative!("go.hamming.lossy_rune_to_byte_conversion") if lossy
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

    # The names of Distance's two strands, as `a` and `b`.
    memoize
    def strands
      names = distance ? string_parameters(distance) : []
      names.size == 2 ? { "a" => names[0], "b" => names[1] } : {}
    end

    def strand?(node) = strands.values.any? { |strand| text_of(strand) == text_of(node) }

    # The bindings of each loop that ranges over a strand: its `index`, its
    # `value` (if it has one) and its `body`.
    memoize
    def range_loops
      codes = ["for {{index}}, {{value}} := range {{strand}} { {{...}} }", "for {{index}} := range {{strand}} { {{...}} }"]
      all_matches(tree, codes, {}).filter_map do |loop|
        found = match(loop, *codes)
        found.merge("body" => loop[:body]) if strand?(found["strand"])
      end
    end

    # r != rune(b[i]), either way round.
    def compares_rune_with_byte?(loop)
      return false unless loop["value"]

      contains?(loop["body"], "{{value}} == rune({{_}}[{{index}}])", "{{value}} != rune({{_}}[{{index}}])",
                "rune({{_}}[{{index}}]) == {{value}}", "rune({{_}}[{{index}}]) != {{value}}", bindings: loop.slice("value", "index"))
    end

    def indexes_by_rune_index?(loop)
      all_matches(loop["body"], ["{{strand}}[{{index}}]"], loop.slice("index")).any? { |indexed| strand?(indexed.children.first) }
    end

    # a[i] != b[i]
    def compares_bytes?
      return false if strands.empty?

      contains?(body(distance), "{{a}}[{{_}}] != {{b}}[{{_}}]", "{{a}}[{{_}}] == {{b}}[{{_}}]",
                "{{b}}[{{_}}] != {{a}}[{{_}}]", "{{b}}[{{_}}] == {{a}}[{{_}}]", bindings: strands)
    end

    def non_zero_number?(node)
      node = node.children.last if node.type == "unary_expression"
      %w[int_literal float_literal].include?(node.type) && node.text.to_f != 0
    end
  end
end
