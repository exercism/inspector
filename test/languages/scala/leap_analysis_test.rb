require_relative "stage_helper"

class ScalaLeapAnalysisTest < Minitest::Test
  include ScalaAnalysis

  def test_the_exemplar_gets_no_comment
    assert_empty analyse("def leapYear(year: Int): Boolean =\n    def divisibleBy(i: Int) = year % i == 0\n    " \
                         "divisibleBy(4) && (divisibleBy(400) || !divisibleBy(100))")
  end

  def test_a_missing_return_type
    assert_equal ["scala.general.no_return_type"], analyse("def leapYear(year: Int) = year % 4 == 0")
  end

  def test_a_return
    assert_equal ["scala.general.unnecessary_return"], analyse("def leapYear(year: Int): Boolean = return year % 4 == 0")
  end

  def test_a_main_function
    assert_equal ["scala.general.has_main_function", "scala.general.do_not_write_to_console"],
      analyse("def leapYear(year: Int): Boolean = year % 4 == 0\n  def main(args: Array[String]): Unit = println(leapYear(2000))")
  end

  def test_a_conditional
    assert_equal ["scala.leap.no_conditionals"],
      analyse("def leapYear(year: Int): Boolean = if year % 100 == 0 then year % 400 == 0 else year % 4 == 0")
    assert_equal ["scala.leap.no_conditionals"],
      analyse("def leapYear(year: Int): Boolean = year % 4 match\n    case 0 => true\n    case _ => false")
  end

  def test_a_loop
    assert_equal ["scala.leap.no_loops"], analyse("def leapYear(year: Int): Boolean = (for d <- List(4) yield year % d == 0).head")
  end

  def test_the_date_api
    assert_equal ["scala.leap.no_date_api_call"], analyse("def leapYear(year: Int): Boolean = LocalDate.of(year, 1, 1).isLeapYear")
    assert_equal ["scala.leap.no_date_api_call"], analyse("def leapYear(year: Int): Boolean = java.time.Year.isLeap(year)")
  end

  private
  def analyse(body) = comments("leap", "object Leap:\n  #{body}\n")
end
