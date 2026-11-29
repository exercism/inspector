require_relative "stage_helper"

class JavaHammingAnalysisTest < Minitest::Test
  include JavaAnalysis

  def test_comparing_characters_gets_no_comment
    assert_empty analyse(<<~JAVA)
      int getHammingDistance() { return (int) IntStream.range(0, a.length()).filter(i -> a.charAt(i) != b.charAt(i)).count(); }
    JAVA
  end

  def test_character_literals
    assert_equal ["java.hamming.avoid_character_literals"],
      analyse("int getHammingDistance() { return a.chars().reduce(0, (sum, c) -> c == 'A' ? sum : sum + 1); }")
  end

  def test_reduce
    assert_equal ["java.hamming.should_use_stream_filter_and_count"],
      analyse(<<~JAVA)
        int getHammingDistance() { return IntStream.range(0, a.length()).reduce(0, (sum, i) -> a.charAt(i) == b.charAt(i) ? sum : sum + 1); }
      JAVA
  end

  def test_a_method_over_20_lines
    assert_equal [["java.general.method_too_long", { methodNames: "getHammingDistance" }]],
      analyse("int getHammingDistance() {\n#{statements(19)}\n  return 0;\n}")
    assert_empty analyse("int getHammingDistance() {\n#{statements(17)}\n  return 0;\n}")
  end

  def test_a_constructor_over_20_lines
    assert_equal [["java.general.constructor_too_long", { constructorNames: "Hamming" }]],
      analyse("Hamming(String a, String b) {\n#{statements(19)}\n  this.a = a;\n}\nint getHammingDistance() { return 0; }")
  end

  private
  def analyse(body) = comments("hamming", "class Hamming {\n#{body}\n}\n")

  # One statement on each line.
  def statements(count) = Array.new(count) { |i| "  int x#{i} = #{i};" }.join("\n")
end
