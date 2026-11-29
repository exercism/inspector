require_relative "stage_helper"

class CrystalSieveAnalysisTest < Minitest::Test
  include CrystalAnalysis

  def test_modulo_or_division
    assert_equal ["crystal.sieve.do_not_use_div_rem"], analyse("(2..limit).select { |i| (2...i).none? { |d| i % d == 0 } }")
    assert_equal ["crystal.sieve.do_not_use_div_rem"], analyse("limit / 2")
  end

  def test_marking_multiples
    assert_empty analyse("marks = Array.new(limit + 1, true)\n(2..limit).step(2) { |i| marks[i] = false }\nmarks")
  end

  private
  def analyse(body) = comments("sieve", "module Primes\n  def self.sieve(limit)\n#{body}\n  end\nend\n")
end
