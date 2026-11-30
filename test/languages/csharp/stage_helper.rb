require "test_helper"

# Runs C#'s stages by hand, for the tests of each stage.
module CSharpStages
  CSharp = Rosetta::Languages::CSharp

  def parse(source) = Rosetta::Engine::Grammar["c_sharp"].parse(Rosetta::Engine.clean(source))

  # GenerateAST's tree for the source, with the brackets that only group
  # unwrapped, as the representation sees it (see Engine::PrepareFile).
  def generate_ast(source) = CSharp::Common::Spec.unwrap_brackets(CSharp::Common::GenerateAST.(parse(source)))

  # The tree after GenerateAST, the engine's dropping of imports and
  # Normalise (see Engine::PrepareFile).
  def prepare(source) = Rosetta::Engine::PrepareFile.(CSharp::Common::Spec, source)

  def write(tree) = Rosetta::Engine::Serialize.(tree)
end

# Runs C#'s analysis for an exercise, for the tests of its checks.
module CSharpAnalysis
  # The analysis's tree of the source (see Engine::Analyse).
  def analysis_tree(source)
    language = CSharpStages::CSharp::Common::Spec
    tree = Rosetta::Engine::Grammar[language.grammar].parse(Rosetta::Engine.clean(source), spans: true, **language.parse_options)
    language.run_stage(:Normalise, language.run_stage(:GenerateAST, tree))
  end

  # The value of the last `return` or `=>` in the tree.
  def last_returned(tree)
    found = nil
    tree.each_descendant do |node|
      found = node.named_children.first if %w[return_statement arrow_expression_clause].include?(node.type)
    end
    found
  end

  # Each comment as its key, with its params if it has any.
  def comments(slug, source)
    analysis = Rosetta::Generate.("csharp", { "Solution.cs" => source }, outputs: %i[analysis], exercise_slug: slug)[:analysis]
    analysis.fetch(:comments).map { |comment| comment[:params] ? [comment[:comment], comment[:params]] : comment[:comment] }
  end
end
