# docs/analysis.md defines the helpers in this file.
module Rosetta::Languages::Crystal::Analysis
  class PasswordLock < Common
    guard_reuse! "encrypt", in: "unlock?", item_1: "PasswordLock#unlock?", item_2: "PasswordLock#encrypt"
  end
end
