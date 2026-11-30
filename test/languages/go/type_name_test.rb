require_relative "stage_helper"

class GoTypeNameTest < Minitest::Test
  include GoAnalysis

  def test_names_and_aliases
    assert_equal "string", name_of("string")
    assert_equal "byte", name_of("uint8")
    assert_equal "rune", name_of("int32")
    assert_equal "strings.Builder", name_of("strings.Builder")
  end

  def test_slices_arrays_and_maps
    assert_equal "[]rune", name_of("[]int32")
    assert_equal "[3]int", name_of("[3]int")
    assert_equal "map[int]string", name_of("map[int]string")
    assert_equal "map[string][]byte", name_of("map[string][]byte")
  end

  def test_types_it_cant_write
    assert_nil name_of("*int")
    assert_nil name_of("func(int) bool")
    assert_nil Go::Analysis::TypeName.(nil)
  end

  private
  def name_of(type)
    spec = analysis_tree("package p\n\nvar x #{type}\n").children.last.children.first
    Go::Analysis::TypeName.(spec[:type])
  end
end
