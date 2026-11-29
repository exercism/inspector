# docs/analysis.md defines the helpers in this file.
# The exercise teaches access to nested maps, first by hand and then with
# `get_in`.
module Rosetta::Languages::Elixir::Analysis
  class BasketballWebsite < Common
    guard_avoids! "Map.{{_}}", comment: "elixir.basketball-website.no_map", type: :essential
    guard_avoids! "get_in({{...}})", "Kernel.get_in", in: "extract_from_path", comment: "elixir.basketball-website.get_in",
type: :essential
    guard_requires! "get_in({{...}})", "Kernel.get_in", in: "get_in_path", comment: "elixir.basketball-website.get_in",
type: :essential
    guard_common_checks!
  end
end
