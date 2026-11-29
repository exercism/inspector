require_relative "stage_helper"

class JavaSecretsAnalysisTest < Minitest::Test
  include JavaAnalysis

  def test_the_exemplar_gets_no_comment
    assert_empty analyse(<<~JAVA)
      public static int shiftBack(int value, int amount) { return value >>> amount; }
      public static int setBits(int value, int mask) { return value | mask; }
      public static int flipBits(int value, int mask) { return value ^ mask; }
      public static int clearBits(int value, int mask) { return value & ~mask; }
    JAVA
  end

  def test_a_method_without_its_operator
    assert_equal [["java.secrets.use_bitwise_operator", { operatorToUse: "^", calledMethod: "flipBits" }]],
      analyse("public static int flipBits(int value, int mask) { return (value | mask) - (value & mask); }")
  end

  def test_clearing_bits_without_bitwise_not
    assert_equal ["java.secrets.prefer_bitwise_not"],
      analyse("public static int clearBits(int value, int mask) { return value & (mask ^ 0xFFFFFFFF); }")
  end

  def test_a_conditional
    assert_equal ["java.secrets.avoid_conditional_logic"],
      analyse("public static int setBits(int value, int mask) { return mask == 0 ? value : value | mask; }")
  end

  private
  def analyse(body) = comments("secrets", "public class Secrets {\n#{body}\n}\n")
end
