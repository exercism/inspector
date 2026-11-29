require "test_helper"

# Runs TypeScript's stages by hand, for the tests of each stage.
module TypeScriptStages
  TypeScript = Rosetta::Languages::TypeScript

  def parse(source) = Rosetta::Engine::Grammar["typescript"].parse(Rosetta::Engine.clean(source))

  # GenerateAST's tree for the source, with the brackets that only group
  # unwrapped, as the representation sees it (see Engine::PrepareFile).
  def generate_ast(source) = TypeScript::Common::Spec.unwrap_brackets(TypeScript::Common::GenerateAST.(parse(source)))

  # The tree after GenerateAST, the engine's dropping of imports and
  # Normalise (see Engine::PrepareFile).
  def prepare(source) = Rosetta::Engine::PrepareFile.(TypeScript::Common::Spec, source)

  def write(tree) = Rosetta::Engine::Serialize.(tree)
end

# Runs TypeScript's analysis for an exercise, for the tests of its checks.
module TypeScriptAnalysis
  # Each comment as its key, with its params if it has any.
  def comments(slug, source)
    analysis_comments(slug, source).map { |comment| comment[:params] ? [comment[:comment], comment[:params]] : comment[:comment] }
  end

  # Each comment's type, such as "essential".
  def comment_types(slug, source) = analysis_comments(slug, source).map { |comment| comment[:type] }

  private
  def analysis_comments(slug, source)
    analysis = Rosetta::Generate.("typescript", { "solution.ts" => source }, outputs: %i[analysis], exercise_slug: slug)[:analysis]
    analysis.fetch(:comments)
  end
end
