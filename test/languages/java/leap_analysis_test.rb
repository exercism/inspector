require_relative "stage_helper"

class JavaLeapAnalysisTest < Minitest::Test
  include JavaAnalysis

  def test_the_rule_in_one_expression_gets_no_comment
    assert_empty analyse("boolean isLeapYear(int year) { return year % 4 == 0 && (year % 100 != 0 || year % 400 == 0); }")
  end

  def test_an_if_statement
    assert_equal ["java.leap.avoid_if_statements"],
      analyse("boolean isLeapYear(int year) { if (year % 100 == 0) return year % 400 == 0; return year % 4 == 0; }")
  end

  def test_nested_ternaries
    assert_equal ["java.leap.avoid_multiple_ternary"],
      analyse("boolean isLeapYear(int year) { return year % 100 == 0 ? year % 400 == 0 : year % 4 == 0 ? true : false; }")
    assert_empty analyse("boolean isLeapYear(int year) { return year % 100 == 0 ? year % 400 == 0 : year % 4 == 0; }")
  end

  def test_the_standard_library
    assert_equal ["java.leap.no_built_in_methods"],
      comments("leap", "import java.time.Year;\n\nclass Leap { boolean isLeapYear(int year) { return Year.isLeap(year); } }")
    assert_equal ["java.leap.no_built_in_methods"],
      analyse("boolean isLeapYear(int year) { return new java.util.GregorianCalendar().isLeapYear(year); }")
    assert_equal ["java.leap.no_built_in_methods"], analyse("boolean isLeapYear(int year) { return java.time.Year.isLeap(year); }")
  end

  def test_the_years_from_the_tests
    assert_equal ["java.general.avoid_hard_coded_test_cases"],
      analyse("boolean isLeapYear(int year) { return year == 1960 || year == 1996 ? year != 2400 : year == 2000; }")
  end

  def test_more_checks_than_the_rule_needs
    assert_equal ["java.leap.use_minimum_number_of_checks"],
      analyse("boolean isLeapYear(int year) { return year % 4 == 0 && year % 100 != 0 || year % 4 == 0 && year % 400 == 0; }")
  end

  private
  def analyse(body) = comments("leap", "class Leap {\n#{body}\n}\n")
end
