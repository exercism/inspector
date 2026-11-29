require_relative "stage_helper"

class JavaWizardsAndWarriorsAnalysisTest < Minitest::Test
  include JavaAnalysis

  def test_override_annotations_get_no_comment
    assert_empty comments("wizards-and-warriors", <<~JAVA)
      class Warrior extends Fighter {
          @Override
          public String toString() { return "Fighter is a Warrior"; }

          @Override
          int getDamagePoints(Fighter fighter) { return fighter.isVulnerable() ? 10 : 6; }
      }
    JAVA
  end

  def test_an_override_without_its_annotation
    assert_equal ["java.wizards-and-warriors.use_override_annotation"],
      comments("wizards-and-warriors", 'class Wizard extends Fighter { public String toString() { return "Fighter is a Wizard"; } }')
  end

  def test_todo_comments
    assert_equal ["java.general.remove_todo_comments"],
      comments("wizards-and-warriors", "class Wizard extends Fighter {\n    // TODO: implement the Wizard class\n}\n")
  end
end
