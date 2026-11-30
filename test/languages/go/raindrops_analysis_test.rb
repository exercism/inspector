require_relative "stage_helper"

class GoRaindropsAnalysisTest < Minitest::Test
  include GoAnalysis

  def test_adding_each_sound_gets_no_comment
    assert_empty analyse(<<~GO)
      s := ""
      if number%3 == 0 {
      	s += "Pling"
      }
      if number%5 == 0 {
      	s += "Plang"
      }
      if s == "" {
      	return strconv.Itoa(number)
      }
      return s
    GO
  end

  def test_every_combination_written_out
    assert_equal ["go.raindrops.all_combinations_implemented"], analyse(<<~GO)
      if number%15 == 0 {
      	return "PlingPlang"
      }
      return strconv.Itoa(number)
    GO
  end

  def test_sounds_added_with_sprintf
    assert_equal [["go.raindrops.concatenation_via_fmt", { function: "fmt.Sprintf" }]],
      analyse("s := \"\"\nif number%3 == 0 {\n\ts = fmt.Sprintf(\"%sPling\", s)\n}\nreturn s")
  end

  def test_a_string_builder
    assert_equal [["go.raindrops.string_builder_used", { function: "strings.Builder" }]],
      analyse("var sb strings.Builder\nsb.WriteString(\"Pling\")\nreturn sb.String()")
    assert_equal [["go.raindrops.string_builder_used", { function: "bytes.Buffer" }]],
      analyse("var buf bytes.Buffer\nbuf.WriteString(\"Pling\")\nreturn buf.String()")
  end

  def test_a_flag_for_whether_any_sound_applied
    assert_equal [["go.raindrops.remove_extra_bool", { name: "found" }]], analyse(<<~GO)
      s := ""
      found := false
      if number%3 == 0 {
      	s += "Pling"
      	found = true
      }
      if !found {
      	return strconv.Itoa(number)
      }
      return s
    GO
  end

  def test_two_loops
    assert_equal ["go.raindrops.multiple_loops"],
      analyse("s := \"\"\nfor _, f := range []int{3} {\n\t_ = f\n}\nfor _, f := range []int{5} {\n\t_ = f\n}\nreturn s")
  end

  def test_a_loop_over_a_map
    assert_equal ["go.raindrops.loop_over_a_map"], analyse(<<~GO)
      s := ""
      sounds := map[int]string{3: "Pling"}
      for f, sound := range sounds {
      	if number%f == 0 {
      		s += sound
      	}
      }
      return s
    GO
    assert_empty analyse("s := \"\"\nfor _, f := range []int{3} {\n\tif number%f == 0 {\n\t\ts += \"Pling\"\n\t}\n}\nreturn s")
  end

  def test_a_loop_over_a_package_level_map
    loop = "func Convert(number int) string {\n\ts := \"\"\n\tfor f, sound := range sounds {\n\t\tif number%f == 0 {\n" \
           "\t\t\ts += sound\n\t\t}\n\t}\n\treturn s\n}\n"
    assert_equal ["go.raindrops.loop_over_a_map"],
      comments("raindrops", "package raindrops\n\nvar sounds = map[int]string{3: \"Pling\"}\n\n#{loop}")
    assert_equal ["go.raindrops.loop_over_a_map"],
      comments("raindrops", "package raindrops\n\nvar sounds map[int]string\n\n#{loop}")
    assert_empty comments("raindrops", "package raindrops\n\nvar sounds = makeSounds()\n\n#{loop}")
    assert_empty comments("raindrops", "package raindrops\n\nvar sounds = []string{\"Pling\"}\n\n#{loop}")
  end

  def test_a_loop_up_to_the_number
    assert_equal ["go.raindrops.extensive_for_loop"],
      analyse("s := \"\"\nfor i := 1; i <= number; i++ {\n\tif i == 3 && number%i == 0 {\n\t\ts += \"Pling\"\n\t}\n}\nreturn s")
    assert_empty analyse("s := \"\"\nfor i := 3; i <= 7; i += 2 {\n\tif number%i == 0 {\n\t\ts += \"Pling\"\n\t}\n}\nreturn s")
  end

  def test_adding_with_plus
    assert_equal ["go.raindrops.plus_equal_comment"], analyse("s := \"\"\nif number%3 == 0 {\n\ts = s + \"Pling\"\n}\nreturn s")
  end

  def test_general_checks
    assert_equal [["go.general.remove_extra_variable", { name: "s" }]], analyse("s := strconv.Itoa(number)\nreturn s")
    assert_equal ["go.general.strings_compare_used"],
      analyse("s := \"\"\nif strings.Compare(s, \"\") == 0 {\n\ts = strconv.Itoa(number)\n}\nreturn s")
  end

  private
  def analyse(body)
    comments("raindrops", "package raindrops\n\nfunc Convert(number int) string {\n#{body.gsub(/^(?=.)/, "\t")}\n}\n")
  end
end
