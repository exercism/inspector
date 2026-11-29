require_relative "toy_language"

# Checks the helpers of an exercise's analysis on the toy language, whose
# trees come straight from Ruby's grammar.
module ToyLanguage
  class Greeting < Rosetta::Engine::ExerciseAnalysis
    def call
      essential!("toy.no_greet") unless greet
      actionable!("toy.puts_name", name: parameter.fetch("name")) if puts_name?
      informative!("toy.several_ifs") if count(tree, "if {{_}}\n{{...}}\nend") > 1
      celebratory!("toy.x_or_y") if contains?(tree, "x = 1", "y = 1")
    end

    private
    def greet = find(tree, "def greet({{...}})\n{{...}}\nend")
    def parameter = match(greet, "def greet({{name}})\n{{...}}\nend")
    def puts_name? = parameter && contains?(greet, "puts {{name}}", bindings: parameter)
  end

  class FirstStatement < Rosetta::Engine::ExerciseAnalysis
    def call
      informative!("toy.first_is_z") if matches?(tree.children.first, "z = 1")
      stop!
      informative!("toy.after_stop")
    end
  end

  class Silent < Rosetta::Engine::ExerciseAnalysis
    def call = nil
  end

  class Declared < Rosetta::Engine::ExerciseAnalysis
    def self.reuse_comment = "toy.reuse"
    def self.constant_comment = "toy.constant"

    guard_avoids! "puts({{...}})", in: "greet", comment: "toy.no_puts"
    guard_requires! "{{_}}.upcase", in: "shout", comment: "toy.upcase", type: :essential
    guard_reuses! "greet", in: "shout"
    guard_constant_for! 42

    private
    def all_functions
      found = []
      tree.each_descendant { |node| found << node if node.type == "method" }
      found
    end

    def function_name(method) = method[:name].text
  end

  class Guarded < Rosetta::Engine::ExerciseAnalysis
    guards << [:informative!, "toy.guard"]

    def call = informative!("toy.call")
  end
end

class ExerciseAnalysisTest < Minitest::Test
  def test_an_essential_comment_ends_the_analysis
    assert_equal [{ comment: "toy.no_greet", type: "essential" }], analyse("if a\nend\nif b\nend")
  end

  def test_other_comments_let_the_analysis_carry_on
    assert_equal ["toy.puts_name", "toy.x_or_y"], keys("def greet(who)\n  puts who\nend\ny = 1")
  end

  def test_stop_ends_the_analysis_with_the_comments_so_far
    comments = ToyLanguage::FirstStatement.(parse("z = 1"), "")
    assert_equal(["toy.first_is_z"], comments.map { |comment| comment[:comment] })
  end

  def test_a_param_that_is_a_node_gives_its_code
    assert_equal [{ comment: "toy.puts_name", params: { name: "who" }, type: "actionable" }],
      analyse("def greet(who)\n  puts who\nend")
  end

  def test_bindings_must_match_the_same_code
    assert_empty analyse("def greet(who)\n  puts other\nend")
  end

  def test_a_count_leaves_out_matches_inside_another_match
    assert_empty analyse("def greet\nend\nif a\n  if b\n  end\nend")
    assert_equal ["toy.several_ifs"], keys("def greet\nend\nif a\nend\nif b\nend")
  end

  def test_contains_looks_for_any_of_the_codes
    assert_equal ["toy.x_or_y"], keys("def greet\nend\ny = 1")
  end

  def test_match_looks_only_at_the_node_itself
    assert_equal [{ comment: "toy.first_is_z", type: "informative" }], ToyLanguage::FirstStatement.(parse("z = 1\nw = 2"), "")
    assert_empty ToyLanguage::FirstStatement.(parse("w = 2\nz = 1"), "")
  end

  def test_a_solution_with_nothing_to_comment_on_gets_no_comment
    assert_empty analyse("def greet\nend")
  end

  def test_declared_guards
    good = "def greet(n)\n  n\nend\ndef shout(n)\n  greet(n).upcase\nend"
    assert_empty declared(good)
    assert_equal ["toy.no_puts"], declared("def greet(n)\n  puts(n)\nend")
    assert_equal ["toy.reuse"], declared("def shout(n)\n  n.upcase\nend")
    assert_equal ["toy.upcase"], declared("def shout(n)\n  greet(n)\nend")
    assert_equal(["toy.constant"], declared("def greet(n)\n  n + 42\nend\nX = 42"))
    assert_empty declared("X = 42")
  end

  def test_guards_run_before_call
    comments = ToyLanguage::Guarded.(parse("x = 1"), "x = 1")
    assert_equal(%w[toy.guard toy.call], comments.map { |comment| comment[:comment] })
  end

  def test_an_analysis_that_ends_without_a_check_gives_no_comment
    assert_empty ToyLanguage::Silent.(parse("x = 1"), "x = 1")
  end

  private
  def declared(source) = ToyLanguage::Declared.(parse(source), source).map { |comment| comment[:comment] }
  def parse(source) = Rosetta::Engine::Grammar["ruby"].parse(source)
  def analyse(source) = ToyLanguage::Greeting.(parse(source), source)
  def keys(source) = analyse(source).map { |comment| comment[:comment] }
end
