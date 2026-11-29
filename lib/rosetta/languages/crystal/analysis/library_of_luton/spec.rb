# docs/analysis.md defines the helpers in this file.
module Rosetta::Languages::Crystal::Analysis
  class LibraryOfLuton < Common
    guard_reuse! "first_letter", in: "initials", item_1: "Library.initials", item_2: "Library.first_letter",
                                 type: :informative
    guard_reuse! "decrypt_character", in: "decrypt_text", item_1: "Library.decrypt_text", item_2: "Library.decrypt_character"
  end
end
