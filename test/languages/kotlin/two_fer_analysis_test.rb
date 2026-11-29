require_relative "stage_helper"

class KotlinTwoFerAnalysisTest < Minitest::Test
  include KotlinAnalysis

  def test_an_expression_body_with_a_template_gets_no_comment
    assert_empty analyse('fun twofer(name: String = "you"): String = "One for $name, one for me."')
  end

  def test_an_overload
    assert_equal ["kotlin.two_fer.too_many_function"],
      analyse("fun twofer(name: String): String = \"One for $name, one for me.\"\nfun twofer(): String = twofer(\"you\")")
  end

  def test_a_second_parameter
    assert_equal ["kotlin.two_fer.wrong_param"],
      analyse('fun twofer(name: String = "you", other: Int = 0): String = "One for $name, one for me."')
  end

  def test_a_nullable_parameter
    assert_equal ["kotlin.two_fer.use_nullable_type"],
      analyse('fun twofer(name: String? = "you"): String = "One for $name, one for me."')
  end

  def test_a_default_other_than_you
    assert_equal ["kotlin.two_fer.wrong_default_value"],
      analyse('fun twofer(name: String = "blue"): String = "One for ${name.replace("blue", "you")}, one for me."')
  end

  def test_a_conditional
    assert_equal ["kotlin.two_fer.use_condition"],
      analyse('fun twofer(name: String = "you"): String = if (name.isEmpty()) "" else "One for $name, one for me."')
    assert_equal ["kotlin.two_fer.use_condition"],
      analyse("fun twofer(name: String = \"you\"): String = when (name) {\n    else -> \"One for $name, one for me.\"\n}")
  end

  def test_a_loop
    assert_equal ["kotlin.two_fer.use_loop", "kotlin.two_fer.no_need_return"],
      analyse("fun twofer(name: String = \"you\"): String {\n    while (false) {}\n    return \"One for $name, one for me.\"\n}")
  end

  def test_a_return
    assert_equal ["kotlin.two_fer.no_need_return"],
      analyse("fun twofer(name: String = \"you\"): String {\n    return \"One for $name, one for me.\"\n}")
  end

  def test_building_the_string_by_hand
    assert_equal ["kotlin.two_fer.no_string_template"],
      analyse('fun twofer(name: String = "you"): String = "One for " + name + ", one for me."')
    assert_equal ["kotlin.two_fer.no_string_template"],
      analyse('fun twofer(name: String = "you"): String = String.format("One for %s, one for me.", name)')
  end

  private
  def analyse(source) = comments("two-fer", "#{source}\n")
end
