require_relative "stage_helper"

class ElixirRemoteControlCarAnalysisTest < Minitest::Test
  include ElixirAnalysis

  def test_a_default_argument_gets_no_comment
    assert_empty analyse('def new(nickname \\\\ "none"), do: %RemoteControlCar{nickname: nickname}')
  end

  def test_no_default_argument
    assert_equal ["elixir.remote-control-car.use_default_argument"],
      analyse("def new, do: new(\"none\")\ndef new(nickname), do: %RemoteControlCar{nickname: nickname}")
  end

  private
  def analyse(body) = comments("remote-control-car", "defmodule RemoteControlCar do\n#{body.gsub(/^(?=.)/, '  ')}\nend\n")
end
