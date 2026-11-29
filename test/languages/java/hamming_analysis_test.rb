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

  private
  def analyse(body) = comments("hamming", "class Hamming {\n#{body}\n}\n")
end
