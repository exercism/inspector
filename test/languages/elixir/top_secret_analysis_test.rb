require_relative "stage_helper"

class ElixirTopSecretAnalysisTest < Minitest::Test
  include ElixirAnalysis

  GOOD = <<~ELIXIR.freeze
    def decode_secret_message(string) do
      {_, parts} = Macro.prewalk(to_ast(string), [], &decode_secret_message_part/2)
      parts |> Enum.reverse() |> Enum.join()
    end
  ELIXIR

  def test_reuse_gets_no_comment
    assert_empty analyse(GOOD)
  end

  def test_no_reuse
    assert_equal ["elixir.top-secret.function_reuse"], analyse(GOOD.sub("to_ast(string)", "Code.string_to_quoted!(string)"))
  end

  private
  def analyse(body) = comments("top-secret", "defmodule TopSecret do\n#{body.gsub(/^(?=.)/, '  ')}\nend\n")
end
