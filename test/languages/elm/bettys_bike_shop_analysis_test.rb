require_relative "stage_helper"

class ElmBettysBikeShopAnalysisTest < Minitest::Test
  include ElmAnalysis

  def slug = "bettys-bike-shop"

  def test_a_missing_import_of_string
    assert_equal ["elm.bettys-bike-shop.import_string"],
analyse("penceToPounds : Int -> Float\npenceToPounds pence =\n    toFloat pence / 100")
    assert_empty analyse("import String\n\npenceToPounds : Int -> Float\npenceToPounds pence =\n    toFloat pence / 100")
    assert_empty analyse("import String exposing (fromFloat)\n\nf : Int\nf =\n    1")
  end

  def test_a_function_without_a_signature
    assert_equal ["elm.bettys-bike-shop.use_signature"],
      analyse("import String\n\npenceToPounds : Int -> Float\npenceToPounds pence =\n    toFloat pence / 100\n\n" \
              "poundsToString pounds =\n    \"£\" ++ String.fromFloat pounds")
  end
end
