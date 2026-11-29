require_relative "stage_helper"

class ElmBandwagonerAnalysisTest < Minitest::Test
  include ElmAnalysis

  def slug = "bandwagoner"

  def test_replace_coach_without_record_update
    assert_equal ["elm.bandwagoner.use_record_update_syntax"],
      analyse("replaceCoach coach team =\n    Team team.name coach team.stats")
    assert_empty analyse("replaceCoach coach team =\n    { team | coach = coach }")
  end

  def test_root_for_team_without_an_extensible_record
    assert_equal ["elm.bandwagoner.use_extensible_record_signature"],
      analyse("rootForTeam : Team -> Bool\nrootForTeam { stats } =\n    stats.wins > stats.losses")
    assert_equal ["elm.bandwagoner.use_extensible_record_signature"],
      analyse("rootForTeam { stats } =\n    stats.wins > stats.losses")
    assert_empty analyse("rootForTeam : { a | stats : Stats } -> Bool\nrootForTeam { stats } =\n    stats.wins > stats.losses")
  end
end
