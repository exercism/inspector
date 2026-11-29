require_relative "stage_helper"

class BashReverseStringAnalysisTest < Minitest::Test
  include BashAnalysis

  def test_a_loop_gets_no_comment
    assert_empty analyse(<<~'BASH')
      #!/usr/bin/env bash

      reversed=""
      for ((i = ${#1} - 1; i >= 0; i--)); do
        reversed+="${1:i:1}"
      done
      echo "$reversed"
    BASH
  end

  def test_using_rev
    assert_equal ["bash.reverse-string.uses_rev"], analyse("echo \"$1\" | rev\n")
    assert_equal ["bash.reverse-string.uses_rev"], analyse("rev <<< \"$1\"\n")
    assert_equal ["bash.reverse-string.uses_rev"], analyse("echo \"$(rev <<< \"$1\")\"\n")
  end

  def test_a_function_called_rev_runs_in_place_of_the_command
    assert_empty analyse("rev() { echo \"$1\"; }\nrev \"$1\"\n")
  end

  def test_the_stubs_comments
    assert_equal ["bash.general.boilerplate_comment"],
      analyse("# Some notes\n#\n# *** PLEASE REMOVE THESE COMMENTS BEFORE SUBMITTING YOUR SOLUTION ***\necho \"$1\"\n")
    assert_empty analyse("# *** please remove these comments ***\necho \"$1\"\n")
  end

  private
  def analyse(source) = comments("reverse-string", source)
end
