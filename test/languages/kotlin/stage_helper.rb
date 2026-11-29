require "test_helper"

# Runs Kotlin's stages by hand, for the tests of each stage.
module KotlinStages
  Kotlin = Rosetta::Languages::Kotlin

  def parse(source)
    Rosetta::Engine::Grammar["kotlin"].parse(Rosetta::Engine.clean(source), **Kotlin::Common::Spec.parse_options)
  end

  # GenerateAST's tree for the source, with the brackets that only group
  # unwrapped, as the representation sees it (see Engine::PrepareFile).
  def generate_ast(source) = Kotlin::Common::Spec.unwrap_brackets(Kotlin::Common::GenerateAST.(parse(source)))

  # The tree after GenerateAST and the engine's dropping of imports (see
  # Engine::PrepareFile).
  def prepare(source) = Rosetta::Engine::PrepareFile.(Kotlin::Common::Spec, source)

  def write(tree) = Rosetta::Engine::Serialize.(tree)

  # The source as the body of a function.
  def in_function(body) = "fun f() {\n#{body}\n}\n"
end

# Runs Kotlin's analysis for an exercise, for the tests of its checks.
module KotlinAnalysis
  # Each comment as its key, with its params if it has any.
  def comments(slug, source)
    analysis = Rosetta::Generate.("kotlin", { "Solution.kt" => source }, outputs: %i[analysis], exercise_slug: slug)[:analysis]
    analysis.fetch(:comments).map { |comment| comment[:params] ? [comment[:comment], comment[:params]] : comment[:comment] }
  end
end
