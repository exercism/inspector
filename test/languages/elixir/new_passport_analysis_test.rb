require_relative "stage_helper"

class ElixirNewPassportAnalysisTest < Minitest::Test
  include ElixirAnalysis

  GOOD = <<~ELIXIR.freeze
    def get_new_passport(now, birthday, form) do
      with {:ok, timestamp} <- enter_building(now),
           {:ok, checksum} <- stamp_form(timestamp, form) do
        {:ok, {timestamp, checksum}}
      else
        {:error, message} -> {:error, message}
      end
    end
  ELIXIR

  def test_with_and_else_gets_no_comment
    assert_empty analyse(GOOD)
  end

  def test_no_with
    assert_equal ["elixir.new-passport.use_with"], analyse("def get_new_passport(now, _, _), do: enter_building(now)")
  end

  def test_with_without_else
    assert_equal ["elixir.new-passport.use_with_else"], analyse(GOOD.sub(/  else\n.*\n/, ""))
  end

  private
  def analyse(body) = comments("new-passport", "defmodule NewPassport do\n#{body.gsub(/^(?=.)/, '  ')}\nend\n")
end
