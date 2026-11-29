require_relative "stage_helper"

class CrystalWeighingMachineAnalysisTest < Minitest::Test
  include CrystalAnalysis

  def test_the_macros
    assert_empty analyse("getter precision : Int32\nsetter metric : Bool = true\nproperty weight = 0.0")
  end

  def test_a_hand_written_getter
    assert_equal [["crystal.weighing-machine.missing_method", { method_name: "getter" }]],
      analyse("def precision\n  @precision\nend\nsetter metric\nproperty weight : Float64")
  end

  def test_a_hand_written_setter
    assert_equal [["crystal.weighing-machine.missing_method", { method_name: "setter" }]],
      analyse("getter precision\ndef metric=(@metric)\nend\nproperty weight")
  end

  def test_a_hand_written_property
    assert_equal [["crystal.weighing-machine.missing_method", { method_name: "property" }]],
      analyse("getter precision\nsetter metric\ngetter weight\nsetter weight")
  end

  private
  def analyse(body) = comments("weighing-machine", "class WeighingMachine\n#{body}\nend\n")
end
