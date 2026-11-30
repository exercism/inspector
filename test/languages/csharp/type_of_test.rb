require_relative "stage_helper"

# Checks C#'s Analysis::TypeOf, on the value that each solution returns.
class CSharpTypeOfTest < Minitest::Test
  include CSharpAnalysis

  def test_strings_written_in_the_code
    assert_equal "string", type_of('string Speak() => "One for you";')
    assert_equal "string", type_of('string Speak() => @"One for you";')
    assert_equal "string", type_of('string Speak() => """One for you""";')
    assert_equal "string", type_of('string Speak(string name) => $"One for {name}";')
    assert_equal "string", type_of('string Speak() => "One for\\tyou";')
  end

  def test_a_join_with_a_string_on_either_side
    assert_equal "string", type_of('string Speak(int count) => "Count: " + count;')
    assert_equal "string", type_of('string Speak(int count) => (count + "!");')
    assert_nil type_of("int Twice(int x) => x + x;"), "an int is a type, but no check needs it yet"
    assert_nil type_of("string Speak(Thing a, Thing b) => a + b;")
  end

  def test_declared_names
    assert_equal "string", type_of("string Speak(string name) => name;")
    assert_equal "string", type_of("string Speak(string? name) => name;")
    assert_equal "string", type_of("string Speak(String name) => name;")
    assert_equal "string", type_of("string Speak(System.String name) => name;")
    assert_equal "string", type_of('string Speak() { string text = "x"; return text; }')
    assert_equal "string", type_of('string Speak() { var text = "x" + 1; return text; }')
    assert_equal "string", type_of('private string _name = "you";', "string Speak() => _name;")
    assert_equal "string", type_of("public string Name { get; set; }", "string Speak() => Name;")
    assert_equal "int", type_of("int Twice(int x) => x;")
  end

  def test_calls
    assert_equal "string", type_of("string Speak(int count) => count.ToString();")
    assert_equal "string", type_of('string Name() => "you";', "string Speak() => Name();")
    assert_equal "string", type_of('string Speak() { string Name() => "you"; return Name(); }')
    greeting = 'public static class Greeting { public static string Name = "you"; public static string Make() => "x"; }'
    assert_equal "string", type_of("string Speak() => Greeting.Name;", other: greeting)
    assert_equal "string", type_of("string Speak() => Greeting.Make();", other: greeting)
  end

  def test_types_that_the_code_does_not_state
    assert_nil type_of("string Speak(string name) => name.Trim();")
    assert_nil type_of("string Speak(Person person) => person.Name;")
    assert_nil type_of("string Speak() => Missing;")
    assert_nil type_of("string Speak() { var text = Make(); return text; }")
    assert_nil type_of('object Speak() { var f = (x) => x; return f; }')
  end

  def test_names_declared_with_two_types
    assert_nil type_of('string Name() => "you";', "int Name(int x) => x;", "string Speak() => Name();")
  end

  private
  # The type of the value returned by the last member.
  def type_of(*members, other: "")
    tree = analysis_tree("#{other}\npublic class Solution\n{\n#{members.join("\n")}\n}\n")
    Rosetta::Languages::CSharp::Analysis::TypeOf.(tree, last_returned(tree))
  end
end
