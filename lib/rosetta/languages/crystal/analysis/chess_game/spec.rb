# docs/analysis.md defines the helpers in this file.
module Rosetta::Languages::Crystal::Analysis
  class ChessGame < Common
    guard_reuse! "valid_square?", in: "move_message", item_1: "Chess.move_message", item_2: "Chess.valid_square?"
    guard_reuse! "nickname", in: "move_message", item_1: "Chess.move_message", item_2: "Chess.nickname"
    guard_reuse! "FILES", in: "valid_square?", item_1: "Chess.valid_square?", item_2: "Chess::FILES"
    guard_reuse! "RANKS", in: "valid_square?", item_1: "Chess.valid_square?", item_2: "Chess::RANKS"
  end
end
