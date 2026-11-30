require_relative "stage_helper"

# Checks C#'s Analysis::FindDeclarations, on the name that each solution
# returns.
class CSharpFindDeclarationsTest < Minitest::Test
  include CSharpAnalysis

  def test_a_parameter
    assert_equal ["parameter"], declarations("string Speak(string name) => name;")
  end

  def test_a_local_hides_a_field
    assert_equal ["variable_declarator"], declarations("string name;\nstring Speak() { string name = \"x\"; return name; }")
  end

  def test_fields_and_properties
    assert_equal ["variable_declarator"], declarations("string name;\nstring Speak() => name;")
    assert_equal ["property_declaration"], declarations("string Name { get; }\nstring Speak() => Name;")
    assert_equal ["parameter"], declarations("string Speak() => Name;", type: "public record Solution(string Name)")
  end

  def test_locals_in_other_scopes
    assert_equal ["variable_declarator"],
      declarations("string name;\nstring Speak() { if (true) { int name = 1; } return name; }")
    assert_equal ["foreach_statement"],
declarations("string Speak(string[] all) { foreach (string name in all) { return name; } return \"\"; }", value: "name")
  end

  def test_a_name_declared_without_a_type
    assert_equal ["parameter"],
declarations("object Speak() { System.Func<string, string> f = name => name; return f; }", value: "name")
  end

  def test_calls
    assert_equal ["method_declaration"],
declarations("string Name() => \"x\";\nstring Speak() => Name();", value: "Name", called: true)
    assert_equal ["local_function_statement"],
      declarations("string Speak() { string Name() => \"x\"; return Name(); }", value: "Name", called: true)
  end

  def test_a_name_declared_nowhere
    assert_empty declarations("string Speak() => name;")
  end

  private
  # The declarations of the last identifier with the value's text, or of
  # the returned name.
  def declarations(members, type: "public class Solution", value: nil, called: false)
    tree = analysis_tree("#{type}\n{\n#{members}\n}\n")
    name = last_returned(tree)
    if value
      name = nil
      tree.each_descendant { |node| name = node if node.type == "identifier" && node.text == value }
    end
    Rosetta::Languages::CSharp::Analysis::FindDeclarations.(tree, name, called:).map(&:type)
  end
end
