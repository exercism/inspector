require_relative "stage_helper"

class CSharpWeighingMachineAnalysisTest < Minitest::Test
  include CSharpAnalysis

  def test_the_exemplar_gets_no_comment
    assert_empty analyse(PRECISION, TARE, FIELD)
  end

  def test_a_property_with_a_body
    assert_equal [["csharp.general.property_is_not_auto_property", { name: "TareAdjustment" }]],
      analyse(PRECISION, "private double tare = 5.0;\npublic double TareAdjustment { get => tare; set { tare = value; } }", FIELD)
    assert_empty analyse(PRECISION, TARE, FIELD)
  end

  def test_precision_with_a_setter
    assert_equal [["csharp.general.property_use_getter_only", { name: "Precision" }]],
      analyse("public int Precision { get; set; }", TARE, FIELD)
    assert_empty analyse(PRECISION, TARE, FIELD)
  end

  def test_a_field_that_is_not_private
    assert_equal [["csharp.general.use_private_visibility", { name: "weight" }]], analyse(PRECISION, TARE, "double weight;")
    assert_empty analyse(PRECISION, TARE, FIELD)
  end

  PRECISION = "public int Precision { get; }".freeze
  TARE = "public double TareAdjustment { get; set; } = 5.0;".freeze
  FIELD = "private double weight;".freeze

  private
  def analyse(precision, tare, field)
    members = <<~CSHARP
      #{field}
      public WeighingMachine(int precision) { Precision = precision; }
      #{precision}
      #{tare}
      public double Weight
      {
          get => weight;
          set
          {
              if (value < 0) throw new ArgumentOutOfRangeException(nameof(value));
              weight = value;
          }
      }
      public string DisplayWeight => $"{Math.Round(Weight - TareAdjustment, Precision).ToString($"F{Precision}")} kg";
    CSHARP
    comments("weighing-machine", "using System;\n\nclass WeighingMachine\n{\n#{members.gsub(/^(?=.)/, '    ')}}\n")
  end
end
