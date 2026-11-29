require_relative "stage_helper"

class GoHammingAnalysisTest < Minitest::Test
  include GoAnalysis

  def test_comparing_runes_gets_no_comment
    assert_empty analyse(<<~GO)
      if len(a) != len(b) {
      	return 0, errors.New("strands differ in length")
      }
      ra, rb := []rune(a), []rune(b)
      count := 0
      for i := range ra {
      	if ra[i] != rb[i] {
      		count++
      	}
      }
      return count, nil
    GO
  end

  def test_comparing_bytes
    assert_equal ["go.hamming.comparing_bytes"], analyse(loop("for i := 0; i < len(a); i++ {", "a[i] != b[i]"))
  end

  def test_bytes_disguised_as_runes
    body = loop("for i := 0; i < len(a); i++ {", "rune(a[i]) != rune(b[i])")
    assert_equal ["go.hamming.comparing_bytes_disguised_as_runes"], analyse(body)
    assert_equal ["informative"], types(body)
  end

  def test_a_rune_compared_with_a_byte
    body = loop("for i, r := range a {", "r != rune(b[i])")
    assert_equal ["go.hamming.mixture_of_runes_and_bytes"], analyse(body)
    assert_equal ["informative"], types(body)
  end

  def test_a_rune_index_used_for_bytes
    body = loop("for i := range a {", "a[i] != b[i]")
    assert_equal ["go.hamming.rune_index_used_with_bytes"], analyse(body)
    assert_equal ["informative"], types(body)
  end

  def test_a_rune_converted_to_a_byte
    body = loop("for i, r := range []rune(a) {\n\t_ = i\n}\nfor _, r := range a {", "byte(r) != 0")
    assert_equal ["go.hamming.lossy_rune_to_byte_conversion"], analyse(body)
    assert_equal ["informative"], types(body)
  end

  def test_conversions_to_strings
    assert_equal ["go.hamming.rune_or_byte_to_string_conversion"],
      analyse(loop("for i := range []rune(a) {", 'string(a[i]) != string(b[i])'))
  end

  def test_repeated_rune_conversions
    assert_equal [["go.hamming.minimize_slice_of_rune_conversions", { name: "a" }]],
      analyse(loop("for i := 0; i < len([]rune(a)); i++ {", "[]rune(a)[i] != []rune(b)[i]"))
  end

  def test_a_capitalised_error_message
    assert_equal ["go.hamming.error_msg_not_capitalized_nor_punctuated"], analyse(guarded('errors.New("Strands differ")'))
    assert_equal ["go.hamming.error_msg_not_capitalized_nor_punctuated"], analyse(guarded('errors.New("strands differ.")'))
    assert_empty analyse(guarded('errors.New("DNA strands differ")'))
  end

  def test_an_out_of_band_value_with_an_error
    assert_equal ["go.hamming.use_zero_values_on_error_return"], analyse(guarded('errors.New("strands differ")', value: "-1"))
  end

  def test_an_error_that_isnt_returned_straight_away
    assert_equal ["go.hamming.return_on_error_case"], analyse(<<~GO)
      var err error
      if len(a) != len(b) {
      	err = errors.New("strands differ")
      }
      return 0, err
    GO
  end

  def test_the_happy_path_inside_the_if
    assert_equal ["go.hamming.invert_if_for_happy_path_on_left"], analyse(<<~GO)
      if len(a) == len(b) {
      	count := 0
      	for i := range []rune(a) {
      		count += i
      	}
      	return count, nil
      }
      return 0, errors.New("strands differ")
    GO
  end

  def test_a_check_for_empty_strands
    body = guarded('errors.New("strands differ")', extra: "if a == \"\" {\n\treturn 0, nil\n}\n")
    assert_equal ["go.hamming.extra_if_strings_empty"], analyse(body)
    assert_equal ["actionable"], types(body)
  end

  def test_counting_with_plus_one
    assert_equal ["go.hamming.use_increase_operator"], analyse("count := 0\ncount += 1\nreturn count, nil")
    assert_equal ["go.hamming.use_increase_operator"], analyse("count := 0\ncount = count + 1\nreturn count, nil")
    assert_empty analyse("count := 0\ncount = count + 2\nreturn count, nil")
  end

  def test_a_naked_return
    assert_equal ["go.hamming.use_of_naked_returns"],
      comments("hamming", "package hamming\n\nfunc Distance(a, b string) (count int, err error) {\n\treturn\n}\n")
  end

  def test_strings_split
    assert_equal ["go.hamming.strings_split_used"], analyse("parts := strings.Split(a, \"\")\n_ = parts\nreturn 0, nil")
  end

  def test_an_empty_error
    assert_equal ["go.hamming.defining_empty_error"], analyse("err := error(nil)\n_ = b\nreturn 0, err")
  end

  def test_changing_the_case
    body = "a = strings.ToUpper(a)\n_ = b\nreturn 0, nil"
    assert_equal ["go.hamming.hamming_is_case_sensitive"], analyse(body)
    assert_equal ["informative"], types(body)
  end

  def test_general_error_checks
    assert_equal ["go.general.omitted_error_message"], analyse(guarded('errors.New("")'))
    assert_equal ["go.general.fmt_errorf_without_parameter"], analyse(guarded('fmt.Errorf("strands differ")'))
    assert_empty analyse(guarded('fmt.Errorf("%s and %s differ", a, b)'))
  end

  def test_a_custom_error
    assert_equal ["go.general.custom_error_created"],
      comments("hamming", "package hamming\n\ntype E struct{}\n\nfunc (e E) Error() string {\n\treturn \"strands differ\"\n}\n")
  end

  def test_strings_compare
    assert_equal ["go.general.strings_compare_used"], analyse("if strings.Compare(a, b) == 0 {\n\treturn 0, nil\n}\nreturn 1, nil")
  end

  def test_trim_space
    body = "a = strings.TrimSpace(a)\n_ = b\nreturn 0, nil"
    assert_equal ["go.general.strings_trim_space_used"], analyse(body)
    assert_equal ["actionable"], types(body)
  end

  def test_an_impossible_length
    assert_equal ["go.general.length_smaller_zero_impossible"],
      analyse("if len(a) <= 0 {\n\treturn 0, nil\n}\n_ = b\nreturn 1, nil")
    assert_empty analyse("if 1 < len(a) {\n\treturn 0, nil\n}\n_ = b\nreturn 1, nil")
  end

  def test_the_length_of_a_string
    assert_equal [["go.general.taking_length_of_string_to_check_empty", { name: "a" }]],
      analyse("if len(a) == 0 {\n\treturn len(b), nil\n}\nreturn 1, nil")
    assert_empty analyse("ra := []rune(a)\nif len(ra) == 0 {\n\treturn len(b), nil\n}\nreturn 1, nil")
  end

  def test_a_declaration_then_an_assignment
    assert_equal [["go.general.use_variable_assignment", { name: "count" }]],
      analyse("var count int\ncount = len(a)\n_ = b\nreturn count, nil")
    assert_empty analyse("var count int\ncount = count + len(a)\n_ = b\nreturn count, nil")
  end

  private
  def analyse(body) = comments("hamming", solution(body))
  def types(body) = comment_types("hamming", solution(body))

  def solution(body) = "package hamming\n\nfunc Distance(a, b string) (int, error) {\n#{body.gsub(/^(?=.)/, "\t")}\n}\n"

  # A loop that counts the places where the condition holds.
  def loop(header, condition) = "count := 0\n#{header}\n\tif #{condition} {\n\t\tcount++\n\t}\n}\nreturn count, nil"

  # An error for strands of different lengths, and a count of 0.
  def guarded(error, value: "0", extra: "")
    "if len(a) != len(b) {\n\treturn #{value}, #{error}\n}\n#{extra}count := 0\ncount++\nreturn count, nil"
  end
end
