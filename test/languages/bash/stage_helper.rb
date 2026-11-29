require "test_helper"

# Runs Bash's stages by hand, for the tests of each stage.
module BashStages
  Bash = Rosetta::Languages::Bash

  def parse(source)
    Rosetta::Engine::Grammar["bash"].parse(Rosetta::Engine.clean(source), **Bash::Common::Spec.parse_options)
  end

  # GenerateAST's tree for the source, with the brackets that only group
  # unwrapped, as the representation sees it (see Engine::PrepareFile).
  def generate_ast(source) = Bash::Common::Spec.unwrap_brackets(Bash::Common::GenerateAST.(parse(source)))

  # The tree after GenerateAST and the engine's dropping of imports (see
  # Engine::PrepareFile).
  def prepare(source) = Rosetta::Engine::PrepareFile.(Bash::Common::Spec, source)

  def write(tree) = Rosetta::Engine::Serialize.(tree)
end

# Runs Bash's analysis for an exercise, for the tests of its checks.
module BashAnalysis
  # Each comment as its key, with its params if it has any.
  def comments(slug, source)
    analysis = Rosetta::Generate.("bash", { "solution.sh" => source }, outputs: %i[analysis], exercise_slug: slug)[:analysis]
    analysis.fetch(:comments).map { |comment| comment[:params] ? [comment[:comment], comment[:params]] : comment[:comment] }
  end
end
