require_relative "stage_helper"

class JavaWizardsAndWarriors2AnalysisTest < Minitest::Test
  include JavaAnalysis

  def test_reusing_the_describe_methods_gets_no_comment
    assert_empty analyse(<<~JAVA)
      public String describe(Character character, Destination destination, TravelMethod travelMethod) {
          return describe(character) + describe(travelMethod) + describe(destination);
      }

      public String describe(Character character, Destination destination) {
          return describe(character, destination, TravelMethod.WALKING);
      }
    JAVA
  end

  def test_two_params_without_reuse
    assert_equal ["java.wizards-and-warriors-2.reuse_code_from_describe_two_params"],
      analyse(<<~JAVA)
        public String describe(Character character, Destination destination) { return "You are a " + character.getCharacterClass(); }
      JAVA
  end

  def test_three_params_without_reuse
    assert_equal ["java.wizards-and-warriors-2.reuse_code_from_describe_three_params"],
      analyse(<<~JAVA)
        public String describe(Character character, Destination destination, TravelMethod travelMethod) { return "You are a " + character.getCharacterClass(); }
      JAVA
  end

  def test_string_format
    assert_equal ["java.general.prefer_string_concatenation"],
      analyse(<<~JAVA)
        public String describe(Character character) { return String.format("You are a level %d %s.", character.getLevel(), character.getCharacterClass()); }
      JAVA
  end

  private
  def analyse(body) = comments("wizards-and-warriors-2", "public class GameMaster {\n#{body}\n}\n")
end
