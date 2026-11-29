require_relative "stage_helper"

class JavaTimFromMarketingAnalysisTest < Minitest::Test
  include JavaAnalysis

  def test_null_checks_get_no_comment
    assert_empty analyse(<<~JAVA)
      public String print(Integer id, String name, String department) { return (id == null ? "" : "[" + id + "] - ") + name; }
    JAVA
  end

  def test_optional
    assert_equal ["java.tim-from-marketing.use_null_literal"],
      analyse(<<~JAVA)
        public String print(Integer id, String name, String department) { return name + Optional.ofNullable(department).orElse("OWNER"); }
      JAVA
  end

  def test_string_format
    assert_equal ["java.general.prefer_string_concatenation"],
      analyse(<<~JAVA)
        public String print(Integer id, String name, String department) { return String.format("%s - %s", name, department); }
      JAVA
  end

  private
  def analyse(body) = comments("tim-from-marketing", "class Badge {\n#{body}\n}\n")
end
