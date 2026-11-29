# docs/analysis.md defines the helpers in this file.
# The exercise teaches `import` with its `only:` and `except:` options.
module Rosetta::Languages::Elixir::Analysis
  class NeedForSpeed < Common
    guard_requires! "import IO, only: {{_}}", comment: "elixir.need-for-speed.import_IO_with_only"
    guard_requires! "import IO.ANSI, except: {{_}}", comment: "elixir.need-for-speed.import_ANSI_with_except"
    guard_common_checks!
  end
end
