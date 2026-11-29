require_relative "stage_helper"

class JavaScriptVehiclePurchaseAnalysisTest < Minitest::Test
  include JavaScriptAnalysis

  EXEMPLAR = <<~JS.freeze
    export function needsLicense(kind) {
      return kind === 'car' || kind === 'truck';
    }

    export function chooseVehicle(option1, option2) {
      const choice = option1 < option2 ? option1 : option2;
      return `${choice} is clearly the better choice.`;
    }

    export function calculateResellPrice(originalPrice, age) {
      if (age < 3) {
        return originalPrice * 0.8;
      } else if (age > 10) {
        return originalPrice * 0.5;
      } else {
        return originalPrice * 0.7;
      }
    }
  JS

  def test_the_exemplar_gets_no_comment
    assert_empty analyse(EXEMPLAR)
  end

  def test_an_if_in_needs_license
    assert_equal ["javascript.vehicle-purchase.unnecessary_if_statement"],
      analyse(EXEMPLAR.sub("return kind === 'car' || kind === 'truck';",
"if (kind === 'car' || kind === 'truck') {\n    return true;\n  }\n  return false;"))
  end

  def test_an_early_return
    assert_equal [["javascript.vehicle-purchase.use_if_else", { function: "calculateResellPrice" }]],
      analyse(EXEMPLAR.sub("} else if (age > 10) {", "}\n  if (age > 10) {"))
  end

  def test_the_choice_text_written_twice
    assert_equal ["javascript.vehicle-purchase.avoid_duplicate_literal_usage"],
      analyse(EXEMPLAR.sub("const choice = option1 < option2 ? option1 : option2;\n" \
                           "  return `${choice} is clearly the better choice.`;",
                           "return option1 < option2\n    ? `${option1} is clearly the better choice.`\n" \
                           "    : option2 + ' is clearly the better choice.';"))
  end

  private
  def analyse(source) = comments("vehicle-purchase", source)
end
