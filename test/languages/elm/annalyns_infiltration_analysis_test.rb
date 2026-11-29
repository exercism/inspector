require_relative "stage_helper"

class ElmAnnalynsInfiltrationAnalysisTest < Minitest::Test
  include ElmAnalysis

  KEY = "elm.annalyns-infiltration.use_bool_operators".freeze

  def slug = "annalyns-infiltration"

  def test_can_fast_attack_needs_not
    assert_equal [KEY], analyse("canFastAttack knightIsAwake =\n    knightIsAwake == False")
    assert_empty analyse("canFastAttack knightIsAwake =\n    not knightIsAwake")
    assert_empty analyse("canFastAttack knightIsAwake =\n    knightIsAwake |> not")
  end

  def test_can_spy_needs_or
    assert_equal [KEY], analyse("canSpy a b c =\n    if a then True else b")
    assert_empty analyse("canSpy a b c =\n    a || b || c")
  end

  def test_can_signal_prisoner_needs_and_or_or
    assert_equal [KEY], analyse("canSignalPrisoner a b =\n    if a then False else b")
    assert_empty analyse("canSignalPrisoner a b =\n    not a && b")
  end

  def test_can_free_prisoner_needs_and_or_or
    assert_equal [KEY], analyse("canFreePrisoner a b c d =\n    if d then not a else False")
    assert_empty analyse("canFreePrisoner a b c d =\n    d && not a || not (a || b || c)")
  end

  def test_a_helper_counts
    assert_empty analyse("canSpy a b c =\n    any a b\n\nany a b =\n    a || b")
  end
end
