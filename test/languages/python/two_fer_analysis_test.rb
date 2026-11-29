require_relative "stage_helper"

class PythonTwoFerAnalysisTest < Minitest::Test
  include PythonAnalysis

  DEFAULT = 'def two_fer(name="you"):'.freeze

  def test_the_exemplar_gets_no_comment
    assert_empty analyse(DEFAULT, '    return f"One for {name}, one for me."')
    assert_empty analyse(DEFAULT, '    return "One for {}, one for me.".format(name)')
  end

  def test_a_solution_with_no_default_value
    lines = ["def two_fer(*names):", '    return "One for " + names[0] + ", one for me."']
    assert_equal ["python.two-fer.no_def_arg"], analyse(*lines)
    assert_equal ["essential"], types(*lines)
  end

  def test_a_default_value_with_type_hints_or_after_other_parameters
    assert_empty analyse('def two_fer(name: str = "you") -> str:', '    return f"One for {name}, one for me."')
    assert_empty analyse('def two_fer(name="you") -> str:', '    return f"One for {name}, one for me."')
    assert_empty analyse('def two_fer(*, name="you"):', '    return f"One for {name}, one for me."')
  end

  def test_a_default_value_on_another_function_does_not_count
    assert_equal ["python.two-fer.no_def_arg"],
      analyse("def greet(name=\"you\"):", '    return f"One for {name}, one for me."', "",
              "def two_fer(*names):", "    return greet(*names)")
  end

  def test_an_if_statement
    ["", "    else:\n        pass", "    elif not name:\n        pass\n    elif name == 1:\n        pass"].each do |rest|
      assert_equal ["python.two-fer.conditionals"],
        analyse("def two_fer(name=None):", "    if name is None:", '        name = "you"', rest, "    return name")
    end
  end

  def test_a_conditional_expression_gets_no_comment
    assert_empty analyse(DEFAULT, '    return f"One for {name if name else \'you\'}, one for me."')
  end

  def test_concatenating_strings
    assert_equal ["python.two-fer.simple_concat"], analyse(DEFAULT, '    return "One for " + name + ", one for me."')
  end

  def test_percent_formatting
    assert_equal ["python.two-fer.percent_formatting"], analyse(DEFAULT, '    return "One for %s, one for me." % name')
    assert_equal ["python.two-fer.percent_formatting"], analyse(DEFAULT, '    return "One for %s, one for me." % (name,)')
  end

  def test_arithmetic_gets_no_comment
    assert_empty analyse(DEFAULT, "    count = 1 + 2 % 3", '    return f"One for {name}, one for me."')
  end

  private
  def analyse(*lines) = comments("two-fer", "#{lines.join("\n")}\n")
  def types(*lines) = comment_types("two-fer", "#{lines.join("\n")}\n")
end
