require_relative "stage_helper"

class ElmSecretsAnalysisTest < Minitest::Test
  include ElmAnalysis

  def slug = "secrets"

  def test_decrypt_without_all_its_helpers
    assert_equal ["elm.secrets.use_all_helper_functions"],
      analyse("decrypt secret =\n    secret |> setBits 1 |> flipBits 2 |> clearBits 3")
    assert_empty analyse("decrypt secret =\n    secret |> shiftBack 1 |> setBits 1 |> flipBits 2 |> clearBits 3")
  end
end
