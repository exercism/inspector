require_relative "stage_helper"

class CrystalPasswordLockAnalysisTest < Minitest::Test
  include CrystalAnalysis

  def test_reusing_encrypt
    assert_empty analyse("@password == encrypt(password)")
  end

  def test_redoing_encrypt
    assert_equal [["crystal.general.reuse", { concept: "function", item_1: "PasswordLock#unlock?", item_2: "PasswordLock#encrypt" }]],
      analyse("@password == password.reverse")
  end

  private
  def analyse(body)
    comments("password-lock", "class PasswordLock\n  def encrypt(password)\n    password.reverse\n  end\n\n" \
                              "  def unlock?(password)\n    #{body}\n  end\nend\n")
  end
end
