require "test_helper"

# Runs ReScript's stages by hand, for the tests of each stage.
module RescriptStages
  Rescript = Rosetta::Languages::Rescript

  def parse(source)
    Rosetta::Engine::Grammar["rescript"].parse(Rosetta::Engine.clean(source), **Rescript::Common::Spec.parse_options)
  end

  # GenerateAST's tree for the source, with the brackets that only group
  # unwrapped, as the representation sees it (see Engine::PrepareFile).
  def generate_ast(source) = Rescript::Common::Spec.unwrap_brackets(Rescript::Common::GenerateAST.(parse(source)))

  # The tree after GenerateAST and the engine's dropping of imports (see
  # Engine::PrepareFile).
  def prepare(source) = Rosetta::Engine::PrepareFile.(Rescript::Common::Spec, source)

  def write(tree) = Rosetta::Engine::Serialize.(tree)
end
