require_relative "stage_helper"

class JavaAnnalynsInfiltrationAnalysisTest < Minitest::Test
  include JavaAnalysis

  def test_boolean_expressions_get_no_comment
    assert_empty analyse(<<~JAVA)
      public static boolean canFastAttack(boolean knightIsAwake) {
          return !knightIsAwake;
      }

      public static boolean canFreePrisoner(boolean knightIsAwake, boolean archerIsAwake, boolean prisonerIsAwake, boolean petDogIsPresent) {
          return petDogIsPresent && !archerIsAwake || prisonerIsAwake && !knightIsAwake && !archerIsAwake;
      }
    JAVA
  end

  def test_an_if_statement
    assert_equal ["java.annalyns-infiltration.avoid_if_statements"],
      analyse(<<~JAVA)
        public static boolean canFastAttack(boolean knightIsAwake) { if (knightIsAwake) { return knightIsAwake; } return !knightIsAwake; }
      JAVA
  end

  def test_returning_a_boolean_literal
    assert_equal ["java.annalyns-infiltration.avoid_boolean_literal_returns"],
      analyse("public static boolean canSpy(boolean a, boolean b) { return a || b ? true : !true; }\n" \
              "public static boolean canFastAttack(boolean a) { return false; }")
  end

  def test_comparing_with_a_boolean_literal
    assert_equal ["java.annalyns-infiltration.avoid_comparison_with_literal"],
      analyse("public static boolean canFastAttack(boolean knightIsAwake) { return knightIsAwake == false; }")
    assert_equal ["java.annalyns-infiltration.avoid_comparison_with_literal"],
      analyse("public static boolean canFastAttack(boolean knightIsAwake) { return true != knightIsAwake; }")
  end

  def test_brackets_around_an_and_inside_an_or
    assert_equal ["java.annalyns-infiltration.some_parentheses_are_redundant"],
      analyse("public static boolean canSpy(boolean k, boolean a, boolean p) { return k || (a && p); }")
    assert_equal ["java.annalyns-infiltration.some_parentheses_are_redundant"],
      analyse("public static boolean canSpy(boolean k, boolean a, boolean p) { return (a && p) || k; }")
    assert_empty analyse("public static boolean canSpy(boolean k, boolean a, boolean p) { return k && (a || p); }")
  end

  private
  def analyse(body) = comments("annalyns-infiltration", "class AnnalynsInfiltration {\n#{body}\n}\n")
end
