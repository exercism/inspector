require_relative "stage_helper"

class GoTypeOfTest < Minitest::Test
  include GoAnalysis

  VARIABLES = { "a" => "string", "ra" => "[]rune", "sounds" => "map[int]string", "r" => "rune" }.freeze

  def test_literals
    assert_equal "string", type_of('"a"')
    assert_equal "rune", type_of("'a'")
    assert_equal "int", type_of("3")
    assert_equal "bool", type_of("true")
  end

  def test_variables
    assert_equal "string", type_of("a")
    assert_nil type_of("unknown")
  end

  def test_conversions
    assert_equal "[]rune", type_of("[]rune(a)")
    assert_equal "byte", type_of("byte(r)")
    assert_equal "rune", type_of("int32(a[0])")
    assert_equal "string", type_of("string(r)")
  end

  def test_indexing_and_slicing
    assert_equal "byte", type_of("a[0]")
    assert_equal "rune", type_of("ra[0]")
    assert_equal "string", type_of("sounds[3]")
    assert_equal "string", type_of("a[1:]")
    assert_equal "[]rune", type_of("ra[1:]")
    assert_nil type_of("unknown[0]")
  end

  def test_calls
    assert_equal "map[int]string", type_of("make(map[int]string)")
    assert_equal "map[int]string", type_of("map[int]string{3: \"Pling\"}")
    assert_equal "[]string", type_of('strings.Split(a, "")')
    assert_equal "string", type_of("strconv.Itoa(3)")
    assert_equal "int", type_of("len(a)")
    assert_nil type_of("f(a)")
  end

  def test_operators
    assert_equal "bool", type_of("a == \"\"")
    assert_equal "string", type_of("a + a")
    assert_nil type_of("a + unknown")
  end

  private
  def type_of(code) = Go::Analysis::TypeOf.(expression(code), VARIABLES)
end
