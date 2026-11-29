require_relative "stage_helper"

class CSharpLeapAnalysisTest < Minitest::Test
  include CSharpAnalysis

  def test_the_exemplar_gets_no_comment
    assert_empty analyse("year % 4 == 0 && (year % 100 != 0 || year % 400 == 0)")
  end

  def test_date_time_is_leap_year
    assert_equal ["csharp.leap.do_not_use_is_leap_year"], analyse("DateTime.IsLeapYear(year)")
    assert_empty analyse("year % 4 == 0 && (year % 100 != 0 || year % 400 == 0)")
  end

  def test_an_if_statement
    assert_equal ["csharp.leap.do_not_use_if_statement"],
      comments("leap", "public static class Leap\n{\n    public static bool IsLeapYear(int year)\n    {\n" \
                       "        if (year % 400 == 0) return true;\n        return year % 4 == 0 && year % 100 != 0;\n    }\n}\n")
    assert_empty analyse("year % 400 == 0 || (year % 4 == 0 && year % 100 != 0)")
  end

  def test_more_checks_than_the_rule_needs
    assert_equal ["csharp.leap.use_minimum_number_of_checks"],
      analyse("year % 4 == 0 && year % 100 != 0 || year % 4 == 0 && year % 400 == 0")
    assert_empty analyse("year % 4 == 0 && (year % 100 != 0 || year % 400 == 0)")
  end

  private
  def analyse(expression)
    comments("leap", "public static class Leap\n{\n    public static bool IsLeapYear(int year) => #{expression};\n}\n")
  end
end
