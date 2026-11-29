# docs/analysis.md defines the helpers in this file.
# The exercise teaches bitstrings, and `type_from_binary` matches the start
# of a file with one.
module Rosetta::Languages::Elixir::Analysis
  class FileSniffer < Common
    guard_requires! "<<{{...}}>>", in: "type_from_binary", comment: "elixir.file-sniffer.use_bitstring", type: :essential
    guard_requires! "{{_}}::{{_}}", in: "type_from_binary", comment: "elixir.file-sniffer.use_bitstring", type: :essential
    guard_common_checks!
  end
end
