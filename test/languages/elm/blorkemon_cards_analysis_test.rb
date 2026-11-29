require_relative "stage_helper"

class ElmBlorkemonCardsAnalysisTest < Minitest::Test
  include ElmAnalysis

  def slug = "blorkemon-cards"

  def test_max_power_without_max
    assert_equal ["elm.blorkemon-cards.use_max"], analyse("maxPower a b =\n    if a.power > b.power then a.power else b.power")
    assert_empty analyse("maxPower a b =\n    max a.power b.power")
    assert_empty analyse("maxPower a b =\n    Basics.max a.power b.power")
  end

  def test_sort_by_monster_name_without_sort_by
    assert_equal ["elm.blorkemon-cards.use_sort_by"], analyse("sortByMonsterName cards =\n    List.sortWith compareNames cards")
    assert_empty analyse("sortByMonsterName cards =\n    List.sortBy .monster cards")
  end

  def test_expected_winner_without_compare_shiny_power
    assert_equal ["elm.blorkemon-cards.use_shiny_power"],
      analyse("expectedWinner a b =\n    case compare a.power b.power of\n        _ -> a.monster")
  end

  def test_expected_winner_without_case
    assert_equal ["elm.blorkemon-cards.use_case"],
      analyse("expectedWinner a b =\n    if compareShinyPower a b == GT then a.monster else b.monster")
    assert_empty analyse("expectedWinner a b =\n    case compareShinyPower a b of\n        GT -> a.monster\n        _ -> b.monster")
  end
end
