# docs/analysis.md defines the helpers in this file.
# The exercise teaches MapSet, with a set of functions for each task. A task
# that needs several functions gets one comment if any of them is missing.
module Rosetta::Languages::Elixir::Analysis
  class GottaSnatchEmAll < Common
    guard_requires! "Enum.reduce", in: "boring_cards", comment: "elixir.gotta-snatch-em-all.boring_cards_use_enum_reduce"
    guard_requires! "Enum.reduce", in: "total_cards", comment: "elixir.gotta-snatch-em-all.total_cards_use_enum_reduce"
    guard_requires! "String.starts_with?", in: "split_shiny_cards",
      comment: "elixir.gotta-snatch-em-all.shiny_cards_use_string_starts_with"

    %w[MapSet.member? MapSet.put].each do |code|
      guard_requires! code, in: "add_card", comment: "elixir.gotta-snatch-em-all.add_card_use_mapset_member_and_put", type: :essential
    end
    %w[MapSet.member? MapSet.put MapSet.delete].each do |code|
      guard_requires! code, in: "trade_card",
        comment: "elixir.gotta-snatch-em-all.trade_card_use_mapset_member_put_and_delete", type: :essential
    end
    guard_requires! "MapSet.new", in: "remove_duplicates",
      comment: "elixir.gotta-snatch-em-all.remove_duplicates_use_mapset_new", type: :essential
    guard_requires! "Enum.sort", in: "remove_duplicates",
      comment: "elixir.gotta-snatch-em-all.remove_duplicates_use_enum_sort", type: :essential
    guard_avoids! "Enum.uniq", in: "remove_duplicates",
      comment: "elixir.gotta-snatch-em-all.remove_duplicates_do_not_use_enum_uniq", type: :essential
    %w[MapSet.difference MapSet.size].each do |code|
      guard_requires! code, in: "extra_cards",
        comment: "elixir.gotta-snatch-em-all.extra_cards_use_mapset_difference_and_size", type: :essential
    end
    guard_requires! "MapSet.intersection", in: "boring_cards",
      comment: "elixir.gotta-snatch-em-all.boring_cards_use_mapset_intersection", type: :essential
    guard_requires! "Enum.sort", in: "boring_cards", comment: "elixir.gotta-snatch-em-all.boring_cards_use_enum_sort", type: :essential
    %w[MapSet.union MapSet.size].each do |code|
      guard_requires! code, in: "total_cards",
        comment: "elixir.gotta-snatch-em-all.total_cards_use_mapset_union_and_size", type: :essential
    end
    guard_requires! "Enum.sort", in: "split_shiny_cards", comment: "elixir.gotta-snatch-em-all.shiny_cards_use_enum_sort",
type: :essential
    guard_common_checks!
  end
end
