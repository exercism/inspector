require_relative "stage_helper"

class CSharpTwoFerAnalysisTest < Minitest::Test
  include CSharpAnalysis

  def test_the_exemplar_gets_no_comment
    assert_empty analyse('public static string Speak(string name = "you") => $"One for {name}, one for me.";')
  end

  def test_an_overload_without_a_name
    assert_equal ["csharp.two-fer.use_default_value_not_overloads"],
      analyse("public static string Speak() => Speak(\"you\");\n" \
              'public static string Speak(string name) => $"One for {name}, one for me.";')
  end

  def test_a_default_other_than_you
    assert_equal [["csharp.two-fer.invalid_default_value", { name: "name", value: '"Bob"' }]],
      analyse('public static string Speak(string name = "Bob") => $"One for {(name == "Bob" ? "you" : name)}, one for me.";')
    assert_empty analyse('public static string Speak(string name = null) => $"One for {name ?? "you"}, one for me.";')
  end

  def test_string_concat
    assert_equal ["csharp.two-fer.use_string_interpolation_not_string_concat"],
      analyse('public static string Speak(string name = "you") => string.Concat("One for ", name, ", one for me.");')
    assert_empty analyse('public static string Speak(string name = "you") => $"One for {name}, one for me.";')
  end

  def test_is_null_or_empty
    assert_equal ["csharp.two-fer.use_null_coalescing_operator_not_is_null_or_empty"],
      analyse('public static string Speak(string name = null) => string.IsNullOrEmpty(name) ? "One for you" : $"One for {name}";')
    assert_empty analyse('public static string Speak(string name = null) => $"One for {name ?? "you"}, one for me.";')
  end

  def test_is_null_or_white_space
    assert_equal ["csharp.two-fer.use_null_coalescing_operator_not_is_null_or_white_space"],
      analyse('public static string Speak(string name = null) => string.IsNullOrWhiteSpace(name) ? "One for you" : $"One for {name}";')
    assert_empty analyse('public static string Speak(string name = null) => $"One for {name ?? "you"}, one for me.";')
  end

  private
  def analyse(members) = comments("two-fer", "public static class TwoFer\n{\n#{members.gsub(/^(?=.)/, '    ')}\n}\n")
end
