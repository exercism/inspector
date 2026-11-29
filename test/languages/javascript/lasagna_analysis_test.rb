require_relative "stage_helper"

class JavaScriptLasagnaAnalysisTest < Minitest::Test
  include JavaScriptAnalysis

  EXEMPLAR = <<~JS.freeze
    export const EXPECTED_MINUTES_IN_OVEN = 40;
    const PREPARATION_MINUTES_PER_LAYER = 2;

    export function remainingMinutesInOven(actualMinutesInOven) {
      return EXPECTED_MINUTES_IN_OVEN - actualMinutesInOven;
    }

    export function preparationTimeInMinutes(numberOfLayers) {
      return numberOfLayers * PREPARATION_MINUTES_PER_LAYER;
    }

    export function totalTimeInMinutes(numberOfLayers, actualMinutesInOven) {
      return preparationTimeInMinutes(numberOfLayers) + actualMinutesInOven;
    }
  JS

  def test_the_exemplar_gets_no_comment
    assert_empty analyse(EXEMPLAR)
  end

  def test_the_constant_declared_with_let
    assert_equal [["javascript.general.prefer_const_over_let_and_var", { kind: "let", name: "EXPECTED_MINUTES_IN_OVEN" }]],
      analyse(EXEMPLAR.sub("export const EXPECTED", "export let EXPECTED"))
  end

  def test_the_oven_time_as_a_number
    assert_equal [["javascript.general.replace_magic_with_identifier", { literal: "40", identifier: "EXPECTED_MINUTES_IN_OVEN" }]],
      analyse(EXEMPLAR.sub("return EXPECTED_MINUTES_IN_OVEN -", "return 40 -"))
  end

  def test_the_layer_time_as_a_number
    assert_equal [["javascript.general.replace_magic_with_identifier", { literal: "2", identifier: "PREPARATION_MINUTES_PER_LAYER" }]],
      analyse(EXEMPLAR.sub("numberOfLayers * PREPARATION_MINUTES_PER_LAYER", "numberOfLayers * 2"))
  end

  def test_redoing_the_preparation_time
    must_call = ["javascript.lasagna.must_call_preparation_time_in_minutes",
                 { target: "totalTimeInMinutes", function: "preparationTimeInMinutes" }]
    source = EXEMPLAR.sub("preparationTimeInMinutes(numberOfLayers) +", "numberOfLayers * PREPARATION_MINUTES_PER_LAYER +")
    assert_equal [must_call], analyse(source)
    assert_equal ["essential"], types(source)
  end

  private
  def analyse(source) = comments("lasagna", source)
  def types(source) = comment_types("lasagna", source)
end
