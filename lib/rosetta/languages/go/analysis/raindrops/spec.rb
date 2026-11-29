# docs/analysis.md defines the helpers in this file.
# The tests call Convert with a number.
module Rosetta::Languages::Go::Analysis
  class Raindrops < Common
    guard_omitted_error_message!
    guard_errorf_without_parameter!
    guard_custom_error!
    guard_strings_compare!
    guard_impossible_length!
    guard_string_length_check!
    guard_variable_assignment!
    guard_extra_variable!

    guard_avoids! "{{x}} = {{x}} + {{_}}", comment: "go.raindrops.plus_equal_comment", type: :informative

    def call
      check_for_every_combination!
      check_for_formatted_sounds!
      check_for_string_builders!
      check_for_extra_bool!
      check_loops!
    end

    private
    ### Checks ###

    # return "PlingPlang", or a `return` for each combination.
    def check_for_every_combination!
      combined = strings_in(tree).any? { |text| text.scan(SOUND).size > 1 } || nodes_of_type(tree, "return_statement").size > 6
      actionable!("go.raindrops.all_combinations_implemented") if combined
    end

    # fmt.Sprintf("%sPling", result)
    def check_for_formatted_sounds!
      formatted = all_matches(tree, ["fmt.Sprintf({{...}})"], {}).any? { |call| strings_in(call).any? { |text| text.match?(SOUND) } }
      actionable!("go.raindrops.concatenation_via_fmt", function: "fmt.Sprintf") if formatted
    end

    # var result strings.Builder
    def check_for_string_builders!
      %w[strings.Builder bytes.Buffer].each do |function|
        next unless contains?(tree, "var {{_}} #{function}", "#{function}{}", "new(#{function})")

        actionable!("go.raindrops.string_builder_used", function:)
      end
    end

    # A variable that remembers whether any sound applied, where checking
    # for an empty result would do:
    #   found := false
    #   ...
    #   if !found { return strconv.Itoa(number) }
    def check_for_extra_bool!
      statements = body(convert)&.children&.first&.children.to_a
      flags = statements.filter_map { |statement| match(statement, "{{x}} := false", "{{x}} := true") }
      flag = flags.find do |bindings|
        statements.any? { |statement| matches?(statement, "if {{x}} { {{...}} }", "if !{{x}} { {{...}} }", bindings:) }
      end
      actionable!("go.raindrops.remove_extra_bool", name: flag["x"]) if flag
    end

    # One loop is enough, and it only needs to visit 3, 5 and 7. A map
    # gives its keys in a random order, so a loop over one can put the
    # sounds in the wrong order.
    def check_loops!
      if loops.size > 1
        actionable!("go.raindrops.multiple_loops")
      elsif loops.any? { |loop| over_a_map?(loop) }
        actionable!("go.raindrops.loop_over_a_map")
      end
      actionable!("go.raindrops.extensive_for_loop") if loops.any? { |loop| up_to_the_number?(loop) }
    end

    ### Questions ###

    SOUND = /Pl.ng/

    memoize
    def convert = function_named("Convert")

    memoize
    def loops = nodes_of_type(tree, "for_statement")

    # The names given a map literal, such as `sounds` in
    # `var sounds = map[int]string{3: "Pling"}`.
    memoize
    def map_names
      patterns = ["{{m}} := map[{{_}}]{{_}}{ {{...}} }", "var {{m}} = map[{{_}}]{{_}}{ {{...}} }"]
      all_matches(tree, patterns, {}).map { |declaration| text_of(match(declaration, *patterns)["m"]) }
    end

    def over_a_map?(loop)
      ranged = match(loop, "for {{...}} := range {{m}} { {{...}} }", "for range {{m}} { {{...}} }")
      ranged && (map_names.include?(text_of(ranged["m"])) || ranged["m"][:type]&.type == "map_type")
    end

    # for i := 1; i <= number; i++
    def up_to_the_number?(loop)
      number = match(convert, "func Convert({{number}} int) string { {{...}} }")
      condition = match(loop, "for {{...}}; {{condition}}; {{...}} { {{...}} }")
      number && condition && contains?(condition["condition"], "{{number}}", bindings: number)
    end
  end
end
