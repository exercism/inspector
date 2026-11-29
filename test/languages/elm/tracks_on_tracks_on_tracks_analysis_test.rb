require_relative "stage_helper"

class ElmTracksOnTracksOnTracksAnalysisTest < Minitest::Test
  include ElmAnalysis

  def slug = "tracks-on-tracks-on-tracks"

  def test_add_language_without_cons
    assert_equal ["elm.tracks-on-tracks-on-tracks.use_cons"],
analyse("addLanguage language languages =\n    [ language ] ++ languages")
    assert_empty analyse("addLanguage language languages =\n    language :: languages")
    assert_empty analyse("addLanguage =\n    (::)")
  end

  def test_count_languages_without_length
    assert_equal ["elm.tracks-on-tracks-on-tracks.use_length"],
analyse("countLanguages languages =\n    List.foldl (\\_ n -> n + 1) 0 languages")
    assert_empty analyse("countLanguages languages =\n    List.length languages")
  end

  def test_reverse_list_without_reverse
    assert_equal ["elm.tracks-on-tracks-on-tracks.use_reverse"], analyse("reverseList languages =\n    List.foldl (::) [] languages")
    assert_empty analyse("reverseList languages =\n    List.reverse languages")
  end

  def test_exciting_list_without_case
    assert_equal ["elm.tracks-on-tracks-on-tracks.use_case"],
analyse("excitingList languages =\n    List.member \"Elm\" (List.take 2 languages)")
    assert_empty analyse("excitingList languages =\n    case languages of\n        \"Elm\" :: _ -> True\n        _ -> False")
  end
end
