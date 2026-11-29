require_relative "stage_helper"

class ElixirFileSnifferAnalysisTest < Minitest::Test
  include ElixirAnalysis

  def test_a_bitstring_match_gets_no_comment
    assert_empty analyse("def type_from_binary(<<0x7F, 0x45, 0x4C, 0x46, _::binary>>), do: \"application/octet-stream\"")
  end

  def test_no_bitstring
    assert_equal ["elixir.file-sniffer.use_bitstring"],
      analyse("@spec type_from_binary(binary) :: String.t()\ndef type_from_binary(file), do: binary_part(file, 0, 4)")
  end

  def test_a_bitstring_without_a_type
    assert_equal ["elixir.file-sniffer.use_bitstring"], analyse("def type_from_binary(<<0x7F, 0x45>>), do: \"a\"")
  end

  private
  def analyse(body) = comments("file-sniffer", "defmodule FileSniffer do\n#{body.gsub(/^(?=.)/, '  ')}\nend\n")
end
