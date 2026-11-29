require_relative "stage_helper"

class CSharpGigasecondAnalysisTest < Minitest::Test
  include CSharpAnalysis

  def test_the_exemplar_gets_no_comment
    assert_empty analyse("public static DateTime Add(DateTime moment) => moment.AddSeconds(1e9);")
  end

  def test_a_new_date_time_from_ticks
    assert_equal ["csharp.gigasecond.do_not_create_datetime"],
      analyse("public static DateTime Add(DateTime moment) => new DateTime(moment.Ticks + 10000000000000000);")
    assert_empty analyse("public static DateTime Add(DateTime moment) => new DateTime(2000, 1, 1).AddSeconds(1e9);")
  end

  def test_adding_something_other_than_seconds
    assert_equal ["csharp.gigasecond.use_add_seconds"],
      analyse("public static DateTime Add(DateTime moment) => moment + TimeSpan.FromSeconds(1e9);")
    assert_equal ["csharp.gigasecond.use_add_seconds"],
      analyse("public static DateTime Add(DateTime moment) => moment.AddDays(11574.074074074);")
  end

  def test_math_pow
    assert_equal [["csharp.gigasecond.use_1e9_not_math_pow", { value: "Math.Pow(10, 9)" }]],
      analyse("public static DateTime Add(DateTime moment) => moment.AddSeconds(Math.Pow(10, 9));")
    assert_empty analyse("public static DateTime Add(DateTime moment) => moment.AddSeconds(1e9);")
  end

  def test_the_number_written_out
    assert_equal [["csharp.gigasecond.use_1e9_or_digit_separator", { value: "1000000000" }]],
      analyse("public static DateTime Add(DateTime moment) => moment.AddSeconds(1000000000);")
    assert_empty analyse("public static DateTime Add(DateTime moment) => moment.AddSeconds(1_000_000_000);")
  end

  private
  def analyse(members) = comments("gigasecond", "using System;\n\npublic static class Gigasecond\n{\n    #{members}\n}\n")
end
