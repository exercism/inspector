require_relative "stage_helper"

class GoRangeTypesTest < Minitest::Test
  RangeTypes = Rosetta::Languages::Go::Analysis::RangeTypes

  def test_strings_slices_and_numbers
    assert_equal %w[int rune], RangeTypes.("string")
    assert_equal %w[int byte], RangeTypes.("[]byte")
    assert_equal %w[int string], RangeTypes.("[3]string")
    assert_equal ["int", nil], RangeTypes.("int")
  end

  def test_maps
    assert_equal %w[int string], RangeTypes.("map[int]string")
    assert_equal ["[2]int", "map[rune]bool"], RangeTypes.("map[[2]int]map[rune]bool")
  end

  def test_types_it_cant_range_over
    assert_nil RangeTypes.("strings.Builder")
    assert_nil RangeTypes.(nil)
  end
end
