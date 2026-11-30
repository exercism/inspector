require_relative "stage_helper"

class GoTwoFerAnalysisTest < Minitest::Test
  include GoAnalysis

  DOCUMENTED = "// Package twofer shares things out.\npackage twofer\n\n".freeze

  def test_a_documented_solution_with_fmt_gets_no_comment
    assert_empty analyse(<<~GO)
      if name == "" {
      	name = "you"
      }
      return fmt.Sprintf("One for %s, one for me.", name)
    GO
  end

  def test_concatenation_with_plus
    assert_equal ["go.two-fer.plus_used_for_concatenation"], analyse('return "One for " + name + ", one for me."')
  end

  def test_strings_join
    assert_equal ["go.two-fer.strings_join_used_for_concatenation"],
      analyse('return strings.Join([]string{"One for", name, "one for me."}, " ")')
  end

  def test_strings_builder
    assert_equal ["go.two-fer.strings_builder_used_for_concatenation"],
      analyse("var sb strings.Builder\nsb.WriteString(name)\nreturn sb.String()")
    assert_equal ["go.two-fer.strings_builder_used_for_concatenation"], analyse("sb := new(strings.Builder)\nreturn sb.String()")
  end

  def test_the_sentence_built_twice
    assert_equal ["go.two-fer.find_minimal_conditional"], analyse(<<~GO)
      if name == "" {
      	return fmt.Sprintf("One for you, one for me.")
      }
      return fmt.Sprintf("One for %s, one for me.", name)
    GO
  end

  def test_the_generic_placeholder
    assert_equal ["go.two-fer.use_fmt_placeholder_for_string"], analyse('return fmt.Sprintf("One for %v, one for me.", name)')
  end

  def test_hard_coded_names
    assert_equal ["go.two-fer.work_with_any_provided_name"], analyse(<<~GO)
      if name == "Alice" {
      	name = "Alice"
      }
      return fmt.Sprintf("One for %s, one for me.", name)
    GO
  end

  def test_a_copy_of_the_parameter
    assert_equal ["go.two-fer.extra_name_variable_created"], analyse(<<~GO)
      n := name
      if n == "" {
      	n = "you"
      }
      return fmt.Sprintf("One for %s, one for me.", n)
    GO
  end

  def test_a_variable_returned_straight_away
    assert_equal [["go.general.remove_extra_variable", { name: "s" }]],
      analyse("s := fmt.Sprintf(\"One for %s, one for me.\", name)\nreturn s")
  end

  def test_trim_space
    assert_equal ["go.general.strings_trim_space_used"],
      analyse("return fmt.Sprintf(\"One for %s, one for me.\", strings.TrimSpace(name))")
  end

  def test_the_length_of_a_string
    assert_equal [["go.general.taking_length_of_string_to_check_empty", { name: "name" }]], analyse(<<~GO)
      if len(name) == 0 {
      	name = "you"
      }
      return fmt.Sprintf("One for %s, one for me.", name)
    GO
    assert_includes analyse(<<~GO), ["go.general.taking_length_of_string_to_check_empty", { name: "who" }]
      who := name
      if len(who) == 0 {
      	who = "you"
      }
      return fmt.Sprintf("One for %s, one for me.", who)
    GO
    trimmed = "if len(strings.TrimSpace(name)) == 0 {\n\treturn \"One for you, one for me.\"\n}\nreturn name"
    assert_includes analyse(trimmed),
      ["go.general.taking_length_of_string_to_check_empty", { name: "name" }]
    refute_includes analyse(<<~GO).map { |comment| Array(comment).first }, "go.general.taking_length_of_string_to_check_empty"
      who := pick(name)
      if len(who) == 0 {
      	who = "you"
      }
      return fmt.Sprintf("One for %s, one for me.", who)
    GO
  end

  def test_the_stub_comments
    stub = "// Package twofer should have a package comment that summarizes what it's about.\npackage twofer\n\n" \
           "// ShareWith should have a comment documenting it.\nfunc ShareWith(name string) string {\n\treturn name\n}\n"
    assert_equal ["go.two-fer.replace_stub_comments"], comments("two-fer", stub)
  end

  def test_missing_doc_comments
    assert_equal ["go.two-fer.missing_package_comment", "go.two-fer.missing_function_comment", "go.general.section_about_comments"],
      comments("two-fer", "package twofer\n\nfunc ShareWith(name string) string {\n\treturn name\n}\n")
  end

  def test_doc_comments_that_dont_start_with_the_name
    assert_equal ["go.two-fer.wrong_package_comment", "go.two-fer.wrong_function_comment", "go.general.section_about_comments"],
      comments("two-fer",
               "// This shares things.\npackage twofer\n\n// It shares.\nfunc ShareWith(name string) string {\n\treturn name\n}\n")
  end

  private
  def analyse(body)
    comments("two-fer", "#{DOCUMENTED}// ShareWith shares.\nfunc ShareWith(name string) string {\n#{body.gsub(/^(?=.)/, "\t")}\n}\n")
  end
end
