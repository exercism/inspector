# docs/analysis.md defines the helpers in this file.
# The tests call ShareWith with a name and with an empty string.
module Rosetta::Languages::Go::Analysis
  class TwoFer < Common
    guard_omitted_error_message!
    guard_errorf_without_parameter!
    guard_custom_error!
    guard_strings_compare!
    guard_trim_space!
    guard_impossible_length!
    guard_string_length_check!
    guard_variable_assignment!
    guard_extra_variable!

    guard_avoids! "strings.Join({{...}})", comment: "go.two-fer.strings_join_used_for_concatenation"
    guard_avoids! "var {{_}} strings.Builder", "strings.Builder{}", "new(strings.Builder)",
                  comment: "go.two-fer.strings_builder_used_for_concatenation"
    guard_avoids! "{{_}} + {{_}}", in: "ShareWith", comment: "go.two-fer.plus_used_for_concatenation", type: :informative

    def call
      check_for_repeated_output!
      check_for_generic_placeholder!
      check_for_hard_coded_names!
      check_for_copied_parameter!
      check_for_stub_comments!
      check_doc_comments!
    end

    private
    ### Checks ###

    # A solution that builds the whole sentence twice, once for "you" and
    # once for the name, only needs a conditional for the name.
    def check_for_repeated_output!
      repeated = count(tree, "fmt.Sprintf({{...}})") > 1 ||
                 strings_in(share_with).sum { |text| text.scan(", one for me.").size } > 1
      actionable!("go.two-fer.find_minimal_conditional") if repeated
    end

    # fmt.Sprintf("One for %v, one for me.", name)
    def check_for_generic_placeholder!
      actionable!("go.two-fer.use_fmt_placeholder_for_string") if strings_in(tree).any? { |text| text.include?("%v") }
    end

    # if name == "Alice" { return "One for Alice, one for me." }
    def check_for_hard_coded_names!
      hard_coded = strings_in(share_with).any? { |text| text.match?(/\b(Alice|Bob)\b/) }
      actionable!("go.two-fer.work_with_any_provided_name") if hard_coded
    end

    # Go passes a string by value, so the function can give the parameter
    # a new value in place of copying it:
    #   n := name
    def check_for_copied_parameter!
      return unless name_parameter

      copied = contains?(body(share_with), "{{_}} := {{name}}", "{{_}} = {{name}}", bindings: name_parameter)
      actionable!("go.two-fer.extra_name_variable_created") if copied
    end

    # The stub's comments, such as "ShareWith should have a comment
    # documenting it.", are there to be replaced.
    def check_for_stub_comments!
      stub = source.lines.any? { |line| line.match?(%r{\A\s*//}) && line.match?(STUB_TEXT) }
      actionable!("go.two-fer.replace_stub_comments") if stub
    end

    # The stub asks for a package comment and a comment on ShareWith. Each
    # should start with the name of what it documents, as godoc expects:
    #   // Package twofer shares things out.
    #   package twofer
    #
    #   // ShareWith says who gets the other one.
    #   func ShareWith(name string) string {
    def check_doc_comments!
      check_doc_comment!("package", doc_comment(/^package\s/), "Package twofer ")
      check_doc_comment!("function", doc_comment(/^func\s+ShareWith\b/), "ShareWith ")
      comment_keys = comments.map { |comment| comment[:comment] }
      informative!("go.general.section_about_comments") if comment_keys.any? { |key| key.match?(/_(package|function)_comment\z/) }
    end

    def check_doc_comment!(kind, lines, prefix)
      if lines.empty?
        actionable!("go.two-fer.missing_#{kind}_comment")
      elsif lines.none? { |line| line.match?(STUB_TEXT) } && !lines.first.start_with?(prefix)
        actionable!("go.two-fer.wrong_#{kind}_comment")
      end
    end

    ### Questions ###

    STUB_TEXT = /should have a (package )?comment|This is a "stub" file|Write some code here to pass/

    memoize
    def share_with = function_named("ShareWith")

    def name_parameter = match(share_with, "func ShareWith({{name}} string) string { {{...}} }")

    # The text of each `//` line straight above the first line that matches
    # the pattern, without the `//`.
    def doc_comment(line_pattern)
      lines = source.lines
      index = lines.index { |line| line.match?(line_pattern) }
      return [] unless index

      above = lines[0...index].reverse.take_while { |line| line.match?(%r{\A\s*//}) }.reverse
      above.map { |line| line.sub(%r{\A\s*//\s*}, "").chomp }
    end
  end
end
