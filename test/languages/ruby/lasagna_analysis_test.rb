require_relative "stage_helper"

class RubyLasagnaAnalysisTest < Minitest::Test
  include RubyAnalysis

  def test_the_exemplar_gets_no_comment
    assert_empty analyse(<<~RUBY)
      EXPECTED_MINUTES_IN_OVEN = 40
      PREPARATION_MINUTES_PER_LAYER = 2

      def remaining_minutes_in_oven(actual_minutes_in_oven)
        EXPECTED_MINUTES_IN_OVEN - actual_minutes_in_oven
      end

      def preparation_time_in_minutes(layers)
        layers * PREPARATION_MINUTES_PER_LAYER
      end

      def total_time_in_minutes(number_of_layers:, actual_minutes_in_oven:)
        preparation_time_in_minutes(number_of_layers) + actual_minutes_in_oven
      end
    RUBY
  end

  def test_an_explicit_return
    assert_equal ["ruby.general.explicit_return"],
      analyse("def remaining_minutes_in_oven(actual)\n  return 40 - actual\nend")
  end

  def test_a_return_at_the_end_of_each_branch_counts
    assert_equal ["ruby.general.explicit_return"],
      analyse("def remaining_minutes_in_oven(actual)\n  if actual\n    return 40 - actual\n  else\n    return 40\n  end\nend")
  end

  def test_redoing_the_preparation_time
    reuse = ["ruby.general.reuse_method", { method: "total_time_in_minutes", helper: "preparation_time_in_minutes" }]
    assert_equal [reuse],
      analyse("def preparation_time_in_minutes(layers)\n  layers * LAYER\nend\n\n" \
              "def total_time_in_minutes(number_of_layers:, actual_minutes_in_oven:)\n" \
              "  number_of_layers * LAYER + actual_minutes_in_oven\nend")
  end

  def test_the_layer_time_as_a_number
    assert_equal [["ruby.general.magic_number", { number: 2 }]], analyse("def preparation_time_in_minutes(layers)\n  layers * 2\nend")
  end

  def test_self_before_a_method_call
    assert_equal ["ruby.general.self_before_method_call"], analyse("def remaining(actual)\n  self.other(actual)\nend")
    assert_empty analyse("def name=(value)\n  self.name = value\nend")
    assert_empty analyse("def kind\n  self.class.name\nend")
  end

  def test_leftover_scaffolding
    assert_equal ["ruby.general.leftover_scaffolding"],
      comments("lasagna", "class Lasagna\n  def remaining(actual)\n    # raise 'Please implement'\n    40 - actual\n  end\nend\n")
    assert_equal ["ruby.general.leftover_scaffolding"], comments("lasagna", "class Lasagna\nend\n\nputs Lasagna.new\n")
    assert_empty comments("lasagna", "require \"date\"\n\nclass Lasagna\nend\n")
  end

  private
  def analyse(body) = comments("lasagna", "class Lasagna\n#{body.gsub(/^(?=.)/, '  ')}\nend\n")
end
