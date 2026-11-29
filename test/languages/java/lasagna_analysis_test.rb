require_relative "stage_helper"

class JavaLasagnaAnalysisTest < Minitest::Test
  include JavaAnalysis

  def test_the_exemplar_gets_no_comment
    assert_empty analyse(<<~JAVA)
      public int expectedMinutesInOven() {
          return 40;
      }

      public int remainingMinutesInOven(int actualMinutes) {
          return expectedMinutesInOven() - actualMinutes;
      }

      public int preparationTimeInMinutes(int layers) {
          return layers * 2;
      }

      public int totalTimeInMinutes(int layers, int actualMinutes) {
          return preparationTimeInMinutes(layers) + actualMinutes;
      }
    JAVA
  end

  def test_redoing_the_expected_time
    reuse = ["java.general.reuse_code", { callingMethod: "remainingMinutesInOven", methodToCall: "expectedMinutesInOven" }]
    assert_equal [reuse], analyse("public int remainingMinutesInOven(int actualMinutes) { return 40 - actualMinutes; }")
  end

  def test_redoing_the_preparation_time
    reuse = ["java.general.reuse_code", { callingMethod: "totalTimeInMinutes", methodToCall: "preparationTimeInMinutes" }]
    assert_equal [reuse], analyse("public int totalTimeInMinutes(int layers, int actual) { return layers * 2 + actual; }")
    assert_empty analyse(<<~JAVA)
      public int totalTimeInMinutes(int layers, int actual) { return this.preparationTimeInMinutes(layers) + actual; }
    JAVA
  end

  def test_a_main_method
    assert_equal ["java.general.do_not_use_main_method"], analyse("public static void main(String[] args) { }")
    assert_empty analyse("public void main(String[] args) { }")
  end

  def test_print_statements
    assert_equal ["java.general.avoid_print_statements"], analyse(<<~JAVA)
      public int expectedMinutesInOven() { System.out.println(40); return 40; }
    JAVA
    assert_equal ["java.general.avoid_print_statements"], analyse(<<~JAVA)
      public int expectedMinutesInOven() { System.err.print(40); return 40; }
    JAVA
    assert_empty analyse("public int expectedMinutesInOven() { return Math.max(40, 0); }")
  end

  def test_todo_comments
    assert_equal ["java.general.remove_todo_comments"], analyse(<<~JAVA)
      public int expectedMinutesInOven() {
          // TODO: Implement
          return 40;
      }
    JAVA
    assert_empty analyse("public int expectedMinutesInOven() {\n    // The recipe says 40.\n    return 40;\n}")
  end

  private
  def analyse(body) = comments("lasagna", "public class Lasagna {\n#{body.gsub(/^(?=.)/, '    ')}\n}\n")
end
