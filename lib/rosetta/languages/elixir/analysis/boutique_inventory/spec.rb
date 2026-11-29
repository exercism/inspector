# docs/analysis.md defines the helpers in this file.
# The exercise teaches the Enum functions, one for each task.
module Rosetta::Languages::Elixir::Analysis
  class BoutiqueInventory < Common
    guard_requires! "Enum.sort_by", in: "sort_by_price", comment: "elixir.boutique-inventory.use_enum_sort_by", type: :essential
    guard_requires! "Enum.filter", "Enum.reject", in: "with_missing_price",
      comment: "elixir.boutique-inventory.use_enum_filter_or_enum_reject", type: :essential
    guard_requires! "Enum.map", in: "update_names", comment: "elixir.boutique-inventory.use_enum_map", type: :essential
    guard_requires! "Enum.into", "Map.new", in: "increase_quantity",
      comment: "elixir.boutique-inventory.increase_quantity_best_function_choice", type: :essential
    guard_avoids! "Enum.map", in: "increase_quantity",
      comment: "elixir.boutique-inventory.increase_quantity_best_function_choice", type: :essential
    guard_requires! "Enum.reduce", in: "total_quantity", comment: "elixir.boutique-inventory.use_enum_reduce", type: :essential
    guard_common_checks!
  end
end
