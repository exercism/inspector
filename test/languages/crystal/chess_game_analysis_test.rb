require_relative "stage_helper"

class CrystalChessGameAnalysisTest < Minitest::Test
  include CrystalAnalysis

  def test_the_exemplar_gets_no_comment
    assert_empty analyse(valid: "RANKS.includes?(rank) && FILES.includes?(file)",
                         message: %(valid_square?(square[1].to_i, square[0]) ? "\#{nickname(first, last)} moved" : "no"))
  end

  def test_redoing_the_helpers
    assert_equal [reuse("Chess.move_message", "Chess.valid_square?"), reuse("Chess.move_message", "Chess.nickname"),
                  reuse("Chess.valid_square?", "Chess::FILES", "constant"), reuse("Chess.valid_square?", "Chess::RANKS", "constant")],
      analyse(valid: "(1..8).includes?(rank) && ('A'..'H').includes?(file)", message: %("\#{first} moved"))
  end

  private
  def reuse(item_1, item_2, concept = "function") = ["crystal.general.reuse", { concept:, item_1:, item_2: }]

  def analyse(valid:, message:)
    comments("chess-game", <<~CRYSTAL)
      module Chess
        RANKS = 1..8
        FILES = 'A'..'H'

        def self.valid_square?(rank, file)
          #{valid}
        end

        def self.nickname(first, last)
          (first[...2] + last[-2..]).upcase
        end

        def self.move_message(first, last, square)
          #{message}
        end
      end
    CRYSTAL
  end
end
