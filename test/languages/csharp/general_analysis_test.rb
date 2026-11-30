require_relative "stage_helper"

# Checks the guards in C#'s analysis/common.rb, through two-fer, which turns
# on the general ones.
class CSharpGeneralAnalysisTest < Minitest::Test
  include CSharpAnalysis

  def test_a_method_that_only_returns
    assert_equal [["csharp.general.use_expression_bodied_member", { name: "Speak" }]],
      analyse('public static string Speak(string name = "you") { return $"One for {name}, one for me."; }')
    assert_empty analyse('public static string Speak(string name = "you") => $"One for {name}, one for me.";')
  end

  def test_a_main_method
    assert_equal ["csharp.general.has_main_method"], analyse("#{SPEAK}\npublic static void Main() { }")
    assert_empty analyse("#{SPEAK}\npublic void Main() { }")
  end

  def test_assigning_and_returning
    assert_equal ["csharp.general.do_not_assign_and_return"],
      analyse('public static string Speak(string name = "you") { var text = $"One for {name}, one for me."; return text; }')
    refute_includes analyse('public static string Speak(string name = "you") { var text = $"One for {name}"; return text + "!"; }'),
      "csharp.general.do_not_assign_and_return"
  end

  def test_a_tuple_declaration_is_not_assigning_and_returning
    assert_empty analyse("public static (int, int) F()\n{\n    var (a, b) = (1, 2);\n    return (a, b);\n}")
  end

  def test_writing_to_the_console
    assert_equal ["csharp.general.do_not_write_to_console"],
      analyse('public static string Speak(string name = "you") { Console.WriteLine(name); return $"One for {name}, one for me."; }')
    assert_empty analyse(SPEAK)
  end

  def test_string_format
    assert_equal ["csharp.general.use_string_interpolation_not_string_format"],
      analyse('public static string Speak(string name = "you") => string.Format("One for {0}, one for me.", name);')
    assert_empty analyse(SPEAK)
  end

  def test_string_concatenation
    concatenation = ["csharp.general.use_string_interpolation_not_string_concatenation"]
    assert_equal concatenation, analyse('public static string Speak(string name = "you") => "One for " + name + ", one for me.";')
    assert_equal concatenation, analyse("public static string Join(string first, string second) => first + second;\n#{SPEAK}")
    assert_equal concatenation, analyse("public static string Join(int count) => count.ToString() + Unit();\n" \
                                        "private static string Unit() => \"kg\";\n#{SPEAK}")
    assert_empty analyse("public static int Twice(int x) => x + x;\n#{SPEAK}")
    assert_empty analyse("public static string Count(int count) => \"Count: \" + count;\n#{SPEAK}"),
      "a `+` of a string and an int gives no comment, as in the original analyzer"
    assert_empty analyse("public static string Shout(string name) => name.ToUpper() + \"!\";\n#{SPEAK}"),
      "the solution doesn't say what ToUpper returns"
  end

  def test_a_null_check
    assert_equal ["csharp.general.use_null_coalescing_operator_not_null_check"],
      analyse('public static string Speak(string name = null) => $"One for {(name == null ? "you" : name)}, one for me.";')
    assert_empty analyse('public static string Speak(string name = null) => $"One for {name ?? "you"}, one for me.";')
  end

  def test_a_constructor_that_sets_a_default_value
    assert_equal [["csharp.general.property_better_use_initializer", { name: "Count" }]], counter("public Counter() { Count = 1; }")
    assert_empty counter("public Counter(int count) { Count = count * 2; }")
  end

  SPEAK = 'public static string Speak(string name = "you") => $"One for {name}, one for me.";'.freeze

  private
  def counter(constructor)
    comments("two-fer", "public class Counter\n{\n    public int Count { get; set; }\n    #{constructor}\n}\n")
  end

  def analyse(members) = comments("two-fer", "public static class TwoFer\n{\n#{members.gsub(/^(?=.)/, '    ')}\n}\n")
end
