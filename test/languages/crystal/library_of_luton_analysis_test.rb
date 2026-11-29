require_relative "stage_helper"

class CrystalLibraryOfLutonAnalysisTest < Minitest::Test
  include CrystalAnalysis

  def test_reusing_the_helpers
    assert_empty analyse(initials: %("\#{first_letter(first)}.\#{first_letter(last)}"),
                         decrypt: "text.chars.map { |c| decrypt_character(c) }.join")
  end

  def test_redoing_the_helpers
    assert_equal [reuse("Library.initials", "Library.first_letter"), reuse("Library.decrypt_text", "Library.decrypt_character")],
      analyse(initials: %("\#{first[0]}.\#{last[0]}"), decrypt: "text.chars.map(&.pred).join")
  end

  private
  def reuse(item_1, item_2) = ["crystal.general.reuse", { concept: "function", item_1:, item_2: }]

  def analyse(initials:, decrypt:)
    comments("library-of-luton", <<~CRYSTAL)
      class Library
        def self.first_letter(title)
          title[0]
        end

        def self.initials(first, last)
          #{initials}
        end

        def self.decrypt_character(character)
          character.pred
        end

        def self.decrypt_text(text)
          #{decrypt}
        end
      end
    CRYSTAL
  end
end
