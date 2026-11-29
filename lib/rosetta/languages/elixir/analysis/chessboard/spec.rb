# docs/analysis.md defines the helpers in this file.
# The exercise teaches ranges, and builds `ranks` and `files` from
# `rank_range` and `file_range`.
module Rosetta::Languages::Elixir::Analysis
  class Chessboard < Common
    guard_calls! "rank_range", in: "ranks", comment: "elixir.chessboard.function_reuse"
    guard_calls! "file_range", in: "files", comment: "elixir.chessboard.function_reuse"
    guard_requires! "<<{{_}}>>", comment: "elixir.chessboard.change_codepoint_to_string_directly"
    guard_common_checks!
  end
end
