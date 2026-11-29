require_relative "stage_helper"

class JavaScriptAnnalynsInfiltrationAnalysisTest < Minitest::Test
  include JavaScriptAnalysis

  def test_the_exemplar_gets_no_comment
    assert_empty analyse("export function canExecuteFastAttack(knightIsAwake) {\n  return !knightIsAwake;\n}\n\n" \
                         "export const canSpy = (knight, archer, prisoner) => knight || archer || prisoner;")
  end

  def test_boolean_literals_end_the_analysis
    source = "export const canExecuteFastAttack = (knightIsAwake) => Boolean(knightIsAwake === false);"
    assert_equal ["javascript.annalyns-infiltration.must_not_use_literals"], analyse(source)
    assert_equal ["essential"], types(source)
  end

  def test_boolean_casts
    source = "export const canSpy = (knight, archer, prisoner) => Boolean(knight || archer || prisoner);"
    assert_equal ["javascript.annalyns-infiltration.must_not_explicitly_cast"], analyse(source)
    assert_equal ["essential"], types(source)
  end

  def test_an_if
    assert_equal ["javascript.annalyns-infiltration.can_simplify_conditionals"],
      analyse("export function canSignalPrisoner(archer, prisoner) {\n  if (archer) return !archer;\n  return prisoner;\n}")
    assert_empty analyse("export function canFreePrisoner(knight, archer, prisoner, dog) {\n  if (dog) return !archer;\n" \
                         "  return prisoner && !knight && !archer;\n}")
  end

  private
  def analyse(source) = comments("annalyns-infiltration", source)
  def types(source) = comment_types("annalyns-infiltration", source)
end
