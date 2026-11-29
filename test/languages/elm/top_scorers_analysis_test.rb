require_relative "stage_helper"

class ElmTopScorersAnalysisTest < Minitest::Test
  include ElmAnalysis

  def slug = "top-scorers"

  def test_remove_insignificant_players_without_dict_filter
    assert_equal ["elm.top-scorers.use_filter"], analyse("removeInsignificantPlayers n dict =\n    Dict.fromList (Dict.toList dict)")
    assert_empty analyse("removeInsignificantPlayers n dict =\n    Dict.filter (\\_ goals -> goals >= n) dict")
  end

  def test_reset_player_goal_count_without_dict_insert
    assert_equal ["elm.top-scorers.use_insert"],
analyse("resetPlayerGoalCount player dict =\n    Dict.update player (always (Just 0)) dict")
    assert_empty analyse("resetPlayerGoalCount player dict =\n    Dict.insert player 0 dict")
  end

  def test_format_players_with_sort
    assert_equal ["elm.top-scorers.dont_use_sort"],
analyse("formatPlayers dict =\n    Dict.keys dict |> List.sort |> String.join \", \"")
    assert_empty analyse("formatPlayers dict =\n    Dict.keys dict |> String.join \", \"")
  end

  def test_combine_games_without_merge
    assert_equal ["elm.top-scorers.use_merge"], analyse("combineGames a b =\n    Dict.union a b")
    assert_empty analyse("combineGames a b =\n    Dict.merge Dict.insert add Dict.insert a b Dict.empty")
  end

  def test_aggregate_scorers
    key = "elm.top-scorers.use_foldl_and_updateGoalCountForPlayer"
    assert_equal [key], analyse("aggregateScorers players =\n    List.foldl (\\p d -> d) Dict.empty players")
    assert_equal [key], analyse("aggregateScorers players =\n    updateGoalCountForPlayer players")
    assert_empty analyse("aggregateScorers players =\n    List.foldl updateGoalCountForPlayer Dict.empty players")
  end

  def test_format_player_without_with_default
    assert_equal ["elm.top-scorers.use_withDefault"],
      analyse("formatPlayer player dict =\n    case Dict.get player dict of\n        Just n -> String.fromInt n\n" \
              "        Nothing -> \"0\"")
    assert_empty analyse("formatPlayer player dict =\n    Dict.get player dict |> Maybe.withDefault 0 |> String.fromInt")
  end
end
