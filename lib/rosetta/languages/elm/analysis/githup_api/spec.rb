# docs/analysis.md defines the helpers in this file.
# The exercise builds each decoder from the smaller ones.
module Rosetta::Languages::Elm::Analysis
  class GithupApi < Common
    guard_requires_each! "decodeId", "decodeName",
                         in: "decodeUser",
                         comment: "elm.githup-api.decode_user_uses_id_and_name_helpers",
                         type: :essential
    guard_requires_each! "decodeId", "decodePullRequestReviewId", "decodeUser", "decodeSide", "decodeLinks",
                         in: "decodeComment",
                         comment: "elm.githup-api.decode_comment_uses_helper_functions",
                         type: :essential
    guard_requires! "decodeComment",
                    in: "decodeComments",
                    comment: "elm.githup-api.decode_comments_uses_decode_comment",
                    type: :essential
  end
end
