require_relative "stage_helper"

class ElmGottaSnatchEmAllAnalysisTest < Minitest::Test
  include ElmAnalysis

  def slug = "gotta-snatch-em-all"

  def test_new_collection_without_singleton
    assert_equal ["elm.gotta-snatch-em-all.use_singleton"], analyse("newCollection card =\n    Set.fromList [ card ]")
    assert_empty analyse("newCollection card =\n    Set.singleton card")
  end

  def test_remove_duplicates_without_set
    assert_equal ["elm.gotta-snatch-em-all.use_set"], analyse("removeDuplicates cards =\n    List.Extra.unique cards")
    assert_empty analyse("removeDuplicates cards =\n    Set.fromList cards |> Set.toList")
  end

  def test_extra_cards_without_diff
    assert_equal ["elm.gotta-snatch-em-all.use_diff"],
      analyse("extraCards a b =\n    Set.filter (\\card -> not (Set.member card b)) a |> Set.size")
    assert_empty analyse("import Set as S exposing (diff)\n\nextraCards a b =\n    diff a b |> S.size")
  end

  def test_boring_cards_without_intersect_or_a_fold
    assert_equal ["elm.gotta-snatch-em-all.use_intersect"], analyse("boringCards collections =\n    []")
    assert_equal ["elm.gotta-snatch-em-all.boringCards_use_fold"],
      analyse("boringCards collections =\n    case collections of\n        [] -> []\n" \
              "        x :: xs -> Set.toList (Set.intersect x x)")
    assert_empty analyse("boringCards collections =\n    List.foldl Set.intersect Set.empty collections |> Set.toList")
  end

  def test_total_cards_without_union_or_a_fold
    assert_equal ["elm.gotta-snatch-em-all.use_union"], analyse("totalCards collections =\n    0")
    assert_equal ["elm.gotta-snatch-em-all.totalCards_use_fold"],
      analyse("totalCards collections =\n    Set.size (Set.union Set.empty Set.empty)")
    assert_empty analyse("totalCards collections =\n    List.foldr Set.union Set.empty collections |> Set.size")
  end

  def test_split_shiny_cards_without_partition
    assert_equal ["elm.gotta-snatch-em-all.use_partition"], analyse("splitShinyCards collection =\n    ( [], Set.toList collection )")
    assert_empty analyse("splitShinyCards collection =\n    Set.partition isShiny collection")
  end
end
