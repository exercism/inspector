require_relative "stage_helper"

class ElmGithupApiAnalysisTest < Minitest::Test
  include ElmAnalysis

  def slug = "githup-api"

  def test_decode_user_without_its_helpers
    assert_equal ["elm.githup-api.decode_user_uses_id_and_name_helpers"],
      analyse("decodeUser =\n    Decode.map2 User decodeId (Decode.field \"name\" Decode.string)")
    assert_empty analyse("decodeUser =\n    Decode.map2 User decodeId decodeName")
  end

  def test_decode_comment_without_its_helpers
    assert_equal ["elm.githup-api.decode_comment_uses_helper_functions"],
      analyse("decodeComment =\n    Decode.map4 Comment decodeId decodePullRequestReviewId decodeUser decodeSide")
    assert_empty analyse("decodeComment =\n" \
                         "    Decode.map5 Comment decodeId decodePullRequestReviewId decodeUser decodeSide decodeLinks\n\n" \
                         "decodeUser =\n    Decode.map2 User decodeId decodeName")
  end

  def test_decode_comments_without_decode_comment
    assert_equal ["elm.githup-api.decode_comments_uses_decode_comment"],
      analyse("decodeComments =\n    Decode.list (Decode.map Comment Decode.int)")
    assert_empty analyse("decodeComments =\n    Decode.list decodeComment")
  end
end
