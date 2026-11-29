require "test_helper"

# Runs Scala's stages by hand, for the tests of each stage.
module ScalaStages
  Scala = Rosetta::Languages::Scala

  def parse(source)
    Rosetta::Engine::Grammar["scala"].parse(Rosetta::Engine.clean(source), **Scala::Common::Spec.parse_options)
  end

  # GenerateAST's tree for the source, with the brackets that only group
  # unwrapped, as the representation sees it (see Engine::PrepareFile).
  def generate_ast(source) = Scala::Common::Spec.unwrap_brackets(Scala::Common::GenerateAST.(parse(source)))

  # The tree after GenerateAST and the engine's dropping of imports (see
  # Engine::PrepareFile).
  def prepare(source) = Rosetta::Engine::PrepareFile.(Scala::Common::Spec, source)

  def write(tree) = Rosetta::Engine::Serialize.(tree)

  # The source as the body of a method in an object.
  def in_method(body) = "object A {\n  def f(a: Int, b: Int, xs: List[Int]) = {\n#{body}\n  }\n}\n"
end

# Runs Scala's analysis for an exercise, for the tests of its checks.
module ScalaAnalysis
  # Each comment as its key, with its params if it has any.
  def comments(slug, source)
    analysis = Rosetta::Generate.("scala", { "Solution.scala" => source }, outputs: %i[analysis], exercise_slug: slug)[:analysis]
    analysis.fetch(:comments).map { |comment| comment[:params] ? [comment[:comment], comment[:params]] : comment[:comment] }
  end
end
