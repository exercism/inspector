require_relative "stage_helper"

# Checks the common checks, which every Elixir exercise turns on, on leap.
class ElixirCommonAnalysisTest < Minitest::Test
  include ElixirAnalysis

  def test_a_clean_solution_gets_no_comment
    assert_empty analyse("def leap_year?(year) do\n  rem(year, 4) == 0 and (rem(year, 100) != 0 or rem(year, 400) == 0)\nend")
  end

  def test_an_anonymous_function_that_could_be_a_capture
    assert_equal [["elixir.solution.use_function_capture", { expected: "&String.upcase/1", actual: "fn x -> String.upcase(x) end" }]],
      analyse("def f(l), do: Enum.map(l, fn x -> String.upcase(x) end)")
    assert_equal [["elixir.solution.use_function_capture", { expected: "&add/2", actual: "&add(&1, &2)" }]],
      analyse("def f(l), do: Enum.reduce(l, 0, &add(&1, &2))")
    assert_empty analyse("def f(l), do: Enum.map(l, fn x -> add(x, 1) end)")
    assert_empty analyse("def f(l, g), do: Enum.map(l, fn x -> g.(x) end)")
  end

  def test_prepending_with_concatenation
    assert_equal ["elixir.solution.list_prepend_head"], analyse("def f(x, l), do: [x] ++ l")
    assert_empty analyse("def f(x, l), do: [x | l]")
  end

  def test_raising_a_function_clause_error
    assert_equal ["elixir.solution.raise_fn_clause_error"], analyse("def f(_), do: raise FunctionClauseError")
    assert_equal ["elixir.solution.raise_fn_clause_error"], analyse("def f(_), do: raise %FunctionClauseError{}")
    assert_empty analyse("def f(_), do: raise ArgumentError")
  end

  def test_unless_with_else
    assert_equal ["elixir.solution.unless_with_else"], analyse("def f(x) do\n  unless x do\n    1\n  else\n    2\n  end\nend")
    assert_empty analyse("def f(x) do\n  unless x do\n    1\n  end\nend")
  end

  def test_the_deprecated_random_module
    assert_equal ["elixir.solution.deprecated_random_module"], analyse("def f, do: :random.uniform(3)")
    assert_empty analyse("def f, do: :rand.uniform(3)")
  end

  def test_debug_functions
    assert_equal ["elixir.solution.debug_functions"], analyse("def f(x), do: IO.inspect(x)")
    assert_equal ["elixir.solution.debug_functions"], analyse("def f(x), do: x |> dbg")
    assert_empty analyse("def f(x), do: IO.puts(x)")
  end

  def test_an_assignment_on_the_last_line
    assert_equal ["elixir.solution.last_line_assignment"], analyse("def f(x) do\n  y = x + 1\nend")
    assert_empty analyse("def f(x) do\n  y = x + 1\n  y\nend")
  end

  def test_function_names
    assert_equal [["elixir.solution.function_name_snake_case", { expected: "leap_year?", actual: "leapYear?" }]],
      analyse("def leapYear?(year), do: year")
  end

  def test_variable_names
    assert_equal [["elixir.solution.variable_name_snake_case", { expected: "the_year", actual: "theYear" }]],
      analyse("def f(theYear), do: theYear")
    assert_empty analyse("def f(the_year), do: the_year")
  end

  def test_module_attribute_names
    assert_equal [["elixir.solution.module_attribute_name_snake_case", { expected: "max_year", actual: "maxYear" }]],
      analyse("@maxYear 10\ndef f, do: @maxYear")
    assert_empty analyse("@max_year 10\ndef f, do: @max_year")
  end

  def test_module_names
    assert_equal [["elixir.solution.module_pascal_case", { expected: "Year.LeapYear", actual: "Year.Leap_year" }]],
      comments("leap", "defmodule Year.Leap_year do\nend\n")
  end

  def test_boolean_function_names
    assert_equal [["elixir.solution.def_with_is", { expected: "def leap?", actual: "def is_leap?" }]],
analyse("def is_leap?(y), do: y")
    assert_equal [["elixir.solution.defguard_with_question_mark", { expected: "defguard is_leap", actual: "defguard leap?" }]],
      analyse("defguard leap?(y) when y > 0")
    assert_equal [["elixir.solution.defmacro_with_is_and_question_mark",
                   { actual: "defmacro is_leap?", option1: "defmacro leap?", option2: "defmacro is_leap" }]],
      analyse("defmacro is_leap?(y), do: y")
    assert_empty analyse("defguard is_leap(y) when y > 0\ndef leap?(y), do: y")
  end

  def test_function_annotation_order
    assert_equal ["elixir.solution.function_annotation_order"],
      analyse("@spec f(integer) :: integer\n@doc \"Hi\"\ndef f(x), do: x")
    assert_equal ["elixir.solution.function_annotation_order"], analyse("def f(0), do: 0\n@doc \"Hi\"\ndef f(x), do: x")
    assert_empty analyse("@doc \"Hi\"\n@spec f(integer) :: integer\ndef f(0), do: 0\ndef f(x), do: x")
  end

  def test_tabs_for_indentation
    assert_equal ["elixir.solution.indentation"], comments("leap", "defmodule Year do\n\tdef f, do: 1\nend\n")
  end

  def test_leftover_comments
    assert_equal ["elixir.solution.boilerplate_comment"], analyse("# Please implement the leap_year? function\ndef f, do: 1")
    assert_equal ["elixir.solution.todo_comment"], analyse("# TODO: tidy this\ndef f, do: 1")
    assert_empty analyse("def f, do: \"Ding! # TODO\"")
  end

  def test_rescue
    assert_equal ["elixir.solution.no_rescue"], analyse("def f(x) do\n  String.to_integer(x)\nrescue\n  _ -> 0\nend")
  end

  def test_an_exercise_can_leave_out_a_check
    assert_empty comments("rpn-calculator", "defmodule RPNCalculator do\n  def f(x) do\n    x.()\n  rescue\n    _ -> 0\n  end\nend\n")
  end

  private
  def analyse(body) = comments("leap", "defmodule Year do\n#{body.gsub(/^(?=.)/, '  ')}\nend\n")
end
