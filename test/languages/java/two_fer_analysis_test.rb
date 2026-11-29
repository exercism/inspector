require_relative "stage_helper"

class JavaTwoFerAnalysisTest < Minitest::Test
  include JavaAnalysis

  def test_the_exemplar_gets_no_comment
    assert_empty analyse('public String twofer(String name) { return "One for " + (name != null ? name : "you") + ", one for me."; }')
  end

  def test_the_names_from_the_tests
    assert_equal ["java.general.avoid_hard_coded_test_cases"],
      analyse(<<~JAVA)
        public String twofer(String name) { return name == null ? "One for you, one for me." : name.equals("Alice") ? "One for Alice, one for me." : "One for Bob, one for me."; }
      JAVA
  end

  def test_an_if_with_a_return_in_each_branch
    assert_equal ["java.two-fer.use_ternary_operator"],
      analyse(<<~JAVA)
        public String twofer(String name) { if (name == null) { return "One for you, one for me."; } else { return "One for " + name + ", one for me."; } }
      JAVA
  end

  def test_two_returns
    assert_equal ["java.two-fer.use_ternary_operator", "java.two-fer.use_one_return"],
      analyse(<<~JAVA)
        public String twofer(String name) { if (name == null) return "One for you, one for me."; return "One for " + name + ", one for me."; }
      JAVA
  end

  def test_string_format
    assert_equal ["java.general.prefer_string_concatenation"],
      analyse('public String twofer(String name) { return String.format("One for %s, one for me.", name == null ? "you" : name); }')
  end

  private
  def analyse(body) = comments("two-fer", "public class Twofer {\n#{body}\n}\n")
end
