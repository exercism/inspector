require_relative "stage_helper"

class ElixirNeedForSpeedAnalysisTest < Minitest::Test
  include ElixirAnalysis

  GOOD = "import IO, only: [puts: 1]\nimport IO.ANSI, except: [color: 1]\ndef print(x), do: puts(x)".freeze

  def test_imports_with_options_get_no_comment
    assert_empty analyse(GOOD)
  end

  def test_imports_without_options
    assert_equal ["elixir.need-for-speed.import_IO_with_only"], analyse(GOOD.sub(", only: [puts: 1]", ""))
    assert_equal ["elixir.need-for-speed.import_ANSI_with_except"], analyse(GOOD.sub(", except: [color: 1]", ""))
  end

  private
  def analyse(body) = comments("need-for-speed", "defmodule NeedForSpeed do\n#{body.gsub(/^(?=.)/, '  ')}\nend\n")
end
