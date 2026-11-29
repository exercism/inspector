require_relative "stage_helper"

class ElmRolePlayingGameAnalysisTest < Minitest::Test
  include ElmAnalysis

  def slug = "role-playing-game"

  def test_introduce_without_with_default
    assert_equal ["elm.role-playing-game.use_withDefault"],
      analyse("introduce { name } =\n    case name of\n        Just n -> n\n        Nothing -> \"Mighty Magician\"")
    assert_empty analyse("introduce { name } =\n    Maybe.withDefault \"Mighty Magician\" name")
  end
end
