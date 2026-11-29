require_relative "stage_helper"

class ElixirSieveAnalysisTest < Minitest::Test
  include ElixirAnalysis

  def test_crossing_out_gets_no_comment
    assert_empty analyse("def primes_up_to(limit), do: sieve(Enum.to_list(2..limit), &cross/2)")
  end

  def test_division
    assert_equal ["elixir.sieve.do_not_use_div_rem"], analyse("def prime?(n, d), do: rem(n, d) != 0")
    assert_equal ["elixir.sieve.do_not_use_div_rem"], analyse("def half(n), do: n / 2")
  end

  private
  def analyse(body) = comments("sieve", "defmodule Sieve do\n#{body.gsub(/^(?=.)/, '  ')}\nend\n")
end
