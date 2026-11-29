require_relative "stage_helper"

class CrystalTwoFerAnalysisTest < Minitest::Test
  include CrystalAnalysis

  def test_interpolation_with_a_default_of_you
    assert_empty analyse(%(def self.two_fer(name : String = "you") : String\n  "One for \#{name}, one for me."\nend))
  end

  def test_string_concatenation
    assert_equal ["crystal.two-fer.string_concatenation"],
      analyse(%(def self.two_fer(name = "you")\n  "One for " + name + ", one for me."\nend))
  end

  def test_a_default_other_than_you
    assert_equal ["crystal.two-fer.incorrect_default_param"],
      analyse(%(def self.two_fer(name = nil)\n  "One for \#{name || "you"}, one for me."\nend))
  end

  def test_an_overload_without_a_default
    assert_empty analyse(%(def self.two_fer\n  "One for you, one for me."\nend\n\n) +
                         %(def self.two_fer(name)\n  "One for \#{name}, one for me."\nend))
  end

  private
  def analyse(body) = comments("two-fer", "module TwoFer\n#{body}\nend\n")
end
