# docs/analysis.md defines the helpers in this file.
# The exercise builds `decode_secret_message` from the functions before it.
module Rosetta::Languages::Elixir::Analysis
  class TopSecret < Common
    guard_calls! "to_ast", "decode_secret_message_part", in: "decode_secret_message",
      comment: "elixir.top-secret.function_reuse", type: :essential
    guard_common_checks!
  end
end
