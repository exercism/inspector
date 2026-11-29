require_relative "stage_helper"

class ScalaTwoFerAnalysisTest < Minitest::Test
  include ScalaAnalysis

  EXEMPLAR = 'def twofer(name: String = "you"): String = s"One for $name, one for me."'.freeze

  def test_the_exemplar_gets_no_comment
    assert_empty analyse(EXEMPLAR)
    assert_empty comments("two-fer", "object Twofer {\n  #{EXEMPLAR}\n}\n")
  end

  def test_a_missing_return_type
    assert_equal ["scala.general.no_return_type"], analyse('def twofer(name: String = "you") = s"One for $name, one for me."')
  end

  def test_a_return
    assert_equal ["scala.general.unnecessary_return"],
      analyse("def twofer(name: String = \"you\"): String =\n    return s\"One for $name, one for me.\"")
  end

  def test_a_main_function
    assert_equal ["scala.general.has_main_function"], analyse("#{EXEMPLAR}\n  def main(args: Array[String]): Unit = ()")
  end

  def test_writing_to_the_console
    assert_equal ["scala.general.do_not_write_to_console"],
      analyse("def twofer(name: String = \"you\"): String =\n    println(name)\n    s\"One for $name, one for me.\"")
    assert_equal ["scala.general.do_not_write_to_console"],
      analyse("def twofer(name: String = \"you\"): String =\n    Console.print(name)\n    s\"One for $name, one for me.\"")
  end

  def test_a_conditional
    assert_equal ["scala.two-fer.no_conditionals"],
      analyse('def twofer(name: String = "you"): String = if name.isEmpty then "x" else s"One for $name, one for me."')
    assert_equal ["scala.two-fer.no_conditionals"],
      analyse("def twofer(name: String = \"you\"): String = name match\n    case n => s\"One for $n, one for me.\"")
  end

  def test_a_loop
    assert_equal ["scala.two-fer.no_loops"],
      analyse('def twofer(name: String = "you"): String = s"One for ${(for c <- name yield c).mkString}, one for me."')
    assert_equal ["scala.two-fer.no_loops"],
      analyse("def twofer(name: String = \"you\"): String =\n    while false do ()\n    s\"One for $name, one for me.\"")
  end

  def test_the_names_from_the_tests
    assert_equal ["scala.general.hard_coded_test_cases"],
      analyse("def twofer(name: String = \"you\"): String =\n    val alice = \"Alice\"\n    s\"One for $name, one for me.\"")
  end

  def test_an_overload_in_place_of_a_default
    assert_equal ["scala.general.unnecessary_function", "scala.two-fer.no_default_param"],
      analyse("def twofer(): String = twofer(\"you\")\n  def twofer(name: String): String = s\"One for $name, one for me.\"")
    assert_equal ["scala.general.unnecessary_function", "scala.two-fer.no_default_param"],
      analyse("def twofer: String = twofer(\"you\")\n  def twofer(name: String): String = s\"One for $name, one for me.\"")
  end

  def test_an_empty_default
    assert_equal ["scala.two-fer.no_conditionals", "scala.two-fer.no_default_param", "scala.two-fer.empty_default_param"],
      analyse('def twofer(name: String = ""): String = s"One for ${if name.isEmpty then "you" else name}, one for me."')
  end

  def test_no_interpolation
    assert_equal ["scala.general.use_string_interpolate"],
      analyse('def twofer(name: String = "you"): String = "One for " + name + ", one for me."')
  end

  private
  def analyse(body) = comments("two-fer", "object Twofer:\n  #{body}\n")
end
