require "test_helper"

# Runs Java's stages by hand, for the tests of each stage.
module JavaStages
  Java = Rosetta::Languages::Java

  def parse(source) = Rosetta::Engine::Grammar["java"].parse(Rosetta::Engine.clean(source))

  # GenerateAST's tree for the source, with the brackets that only group
  # unwrapped, as the representation sees it (see Engine::PrepareFile).
  def generate_ast(source) = Java::Common::Spec.unwrap_brackets(Java::Common::GenerateAST.(parse(source)))

  # The tree after GenerateAST, the engine's dropping of imports and
  # Normalise (see Engine::PrepareFile).
  def prepare(source) = Rosetta::Engine::PrepareFile.(Java::Common::Spec, source)

  def write(tree) = Rosetta::Engine::Serialize.(tree)
end

# Runs Java's analysis for an exercise, for the tests of its checks.
module JavaAnalysis
  # Each comment as its key, with its params if it has any.
  def comments(slug, source)
    analysis = Rosetta::Generate.("java", { "Solution.java" => source }, outputs: %i[analysis], exercise_slug: slug)[:analysis]
    raise analysis.inspect unless analysis[:comments]

    analysis.fetch(:comments).map { |comment| comment[:params] ? [comment[:comment], comment[:params]] : comment[:comment] }
  end
end
