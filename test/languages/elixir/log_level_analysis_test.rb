require_relative "stage_helper"

class ElixirLogLevelAnalysisTest < Minitest::Test
  include ElixirAnalysis

  GOOD = <<~ELIXIR.freeze
    def to_label(level, legacy?) do
      cond do
        level == 0 and not legacy? -> :trace
        true -> :unknown
      end
    end
    def alert_recipient(level, legacy?) do
      cond do
        legacy? -> :dev1
        true -> false
      end
    end
  ELIXIR

  def test_cond_gets_no_comment
    assert_empty analyse(GOOD)
  end

  def test_no_cond
    assert_equal ["elixir.log-level.use_cond"],
      analyse("def to_label(level, _), do: label(level)\ndefp label(0), do: :trace\ndefp label(_), do: :unknown")
  end

  private
  def analyse(body) = comments("log-level", "defmodule LogLevel do\n#{body.gsub(/^(?=.)/, '  ')}\nend\n")
end
