require_relative "stage_helper"

class CrystalArysAmazingLasagnaAnalysisTest < Minitest::Test
  include CrystalAnalysis

  def test_the_exemplar_gets_no_comment
    assert_empty analyse(remaining: "EXPECTED_MINUTES_IN_OVEN - actual", total: "preparation_time_in_minutes(layers) + actual")
  end

  def test_redoing_the_preparation_time
    reuse = ["crystal.general.reuse",
             { concept: "function", item_1: "Lasagna.total_time_in_minutes", item_2: "Lasagna.preparation_time_in_minutes" }]
    assert_equal [reuse], analyse(remaining: "EXPECTED_MINUTES_IN_OVEN - actual", total: "layers * 2 + actual")
  end

  def test_writing_the_oven_time_as_a_number
    reuse = ["crystal.general.reuse",
             { concept: "constant", item_1: "Lasagna.remaining_minutes_in_oven", item_2: "Lasagna::EXPECTED_MINUTES_IN_OVEN" }]
    assert_equal [reuse], analyse(remaining: "40 - actual", total: "preparation_time_in_minutes(layers) + actual")
  end

  private
  def analyse(remaining:, total:)
    comments("arys-amazing-lasagna", <<~CRYSTAL)
      class Lasagna
        EXPECTED_MINUTES_IN_OVEN = 40

        def remaining_minutes_in_oven(actual)
          #{remaining}
        end

        def preparation_time_in_minutes(layers)
          layers * 2
        end

        def total_time_in_minutes(layers, actual)
          #{total}
        end
      end
    CRYSTAL
  end
end
