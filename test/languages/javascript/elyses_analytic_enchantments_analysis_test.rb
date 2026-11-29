require_relative "stage_helper"

class JavaScriptElysesAnalyticEnchantmentsAnalysisTest < Minitest::Test
  include JavaScriptAnalysis

  EXEMPLAR = <<~JS.freeze
    export const getCardPosition = (stack, card) => stack.indexOf(card);
    export const doesStackIncludeCard = (stack, card) => stack.includes(card);
    export const isEachCardEven = (stack) => stack.every((card) => card % 2 === 0);
    export const doesStackIncludeOddCard = (stack) => stack.some((card) => card % 2 === 1);
    export const getFirstOddCard = (stack) => stack.find((card) => card % 2 === 1);
    export const getFirstEvenCardPosition = (stack) => stack.findIndex((card) => card % 2 === 0);
  JS

  def test_the_exemplar_gets_no_comment
    assert_empty analyse(EXEMPLAR)
  end

  def test_a_loop_ends_the_analysis
    source = EXEMPLAR.sub("stack.includes(card)", "{\n  for (const c of stack) if (c === card) return true;\n" \
                                                  "  return false;\n}")
    assert_equal ["javascript.elyses-analytic-enchantments.must_avoid_imperative_loop"], analyse(source)
    assert_equal ["essential"], types(source)
  end

  def test_the_first_missing_method
    built_in = ["javascript.general.prefer_built_in_method", { type: "Array", method: "includes" }]
    assert_equal [built_in],
      analyse(EXEMPLAR.sub("stack.includes(card)", "stack.indexOf(card) !== -1").sub("stack.every(", "!stack.some("))
  end

  private
  def analyse(source) = comments("elyses-analytic-enchantments", source)
  def types(source) = comment_types("elyses-analytic-enchantments", source)
end
