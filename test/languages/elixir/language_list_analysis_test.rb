require_relative "stage_helper"

class ElixirLanguageListAnalysisTest < Minitest::Test
  include ElixirAnalysis

  def test_kernel_functions_get_no_comment
    assert_empty analyse("def count(list), do: length(list)")
  end

  def test_an_enum_function
    assert_equal ["elixir.language-list.do_not_use_enum"], analyse("def count(list), do: Enum.count(list)")
  end

  private
  def analyse(body) = comments("language-list", "defmodule LanguageList do\n#{body.gsub(/^(?=.)/, '  ')}\nend\n")
end
