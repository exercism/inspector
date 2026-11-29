require_relative "stage_helper"

class CrystalCastleDinnerAnalysisTest < Minitest::Test
  include CrystalAnalysis

  def test_reusing_check_drink_with_or
    assert_equal ["crystal.castle-dinner.uses_or"], analyse('check_drink?(drink) || "Apple juice"')
  end

  def test_a_conditional_without_check_drink
    reuse = ["crystal.general.reuse",
             { concept: "function", item_1: "CastleDinner.replace_drink", item_2: "CastleDinner.check_drink?" }]
    assert_equal [reuse, "crystal.castle-dinner.use_or"], analyse('drink.downcase.includes?("i") ? drink : "Apple juice"')
  end

  private
  def analyse(body)
    comments("castle-dinner", <<~CRYSTAL)
      class CastleDinner
        def self.check_drink?(drink)
          drink.downcase.includes?("i") ? drink : nil
        end

        def self.replace_drink(drink)
          #{body}
        end
      end
    CRYSTAL
  end
end
