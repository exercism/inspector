require_relative "stage_helper"

class GoVariableTypesTest < Minitest::Test
  include GoAnalysis

  def test_parameters
    assert_equal({ "a" => "string", "b" => "string", "words" => "[]string" },
      types("func F(a, b string, words ...string) {}"))
  end

  def test_declarations
    assert_equal({ "count" => "int", "s" => "string", "ra" => "[]rune", "m" => "map[int]string", "n" => "int", "k" => "string" },
      types("func F() {\n\tvar count int\n\tvar s = \"x\"\n\tra := []rune(s)\n\tm := make(map[int]string)\n\tn, k := 1, \"q\"\n}"))
  end

  def test_range_loops
    assert_equal({ "a" => "string", "i" => "int", "r" => "rune" }, types("func F(a string) {\n\tfor i, r := range a {\n\t}\n}"))
    assert_equal({ "sounds" => "map[int]string", "f" => "int", "sound" => "string" },
      types("func F(sounds map[int]string) {\n\tfor f, sound := range sounds {\n\t}\n}"))
    assert_equal({ "a" => "string", "r" => "rune" }, types("func F(a string) {\n\tfor _, r := range a {\n\t}\n}"))
  end

  def test_package_level_variables
    assert_equal({ "sounds" => "map[int]string" }, types("var sounds = map[int]string{3: \"Pling\"}\n\nfunc F() {}"))
  end

  def test_names_it_cant_tell
    assert_empty types("func F() {\n\tx := f()\n\tn, err := g()\n}")
    assert_empty types("var s = \"x\"\n\nfunc F() {\n\ts := f()\n}")
    assert_empty types("func F(a string) {\n\tfor _, a := range []int{1} {\n\t}\n}")
  end

  private
  def types(code)
    tree = analysis_tree("package p\n\n#{code}\n")
    Go::Analysis::VariableTypes.(tree.children.find { |node| node.type == "function_declaration" }, tree)
  end
end
