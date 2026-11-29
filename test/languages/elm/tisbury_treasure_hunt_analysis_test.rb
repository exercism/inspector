require_relative "stage_helper"

class ElmTisburyTreasureHuntAnalysisTest < Minitest::Test
  include ElmAnalysis

  def slug = "tisbury-treasure-hunt"

  def test_special_case_swap_possible_without_a_tuple_in_case
    assert_equal ["elm.tisbury-treasure-hunt.use_tuple_in_case"],
      analyse("specialCaseSwapPossible a b c =\n    if a == b then True else False")
    assert_empty analyse("specialCaseSwapPossible a b c =\n    case ( a, b ) of\n        ( \"x\", _ ) -> True\n        _ -> False")
  end

  def test_location_match_without_its_helper
    assert_equal ["elm.tisbury-treasure-hunt.use_placeLocationToTreasureLocation"],
      analyse("treasureLocationMatchesPlaceLocation a b =\n    a == b")
    assert_empty analyse("treasureLocationMatchesPlaceLocation a b =\n    placeLocationToTreasureLocation a == b")
  end

  def test_count_place_treasures_without_tuple_second
    assert_equal ["elm.tisbury-treasure-hunt.use_tuple_second"],
      analyse("countPlaceTreasures place treasures =\n    List.length (List.filter (\\( _, loc ) -> loc == place) treasures)")
    assert_empty analyse("countPlaceTreasures place treasures =\n    treasures |> List.map Tuple.second |> List.length")
  end
end
