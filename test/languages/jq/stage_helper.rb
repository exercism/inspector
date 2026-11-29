require "test_helper"

# Runs jq's stages by hand, for the tests of each stage.
module JqStages
  Jq = Rosetta::Languages::Jq

  def parse(source)
    Rosetta::Engine::Grammar["jq"].parse(Rosetta::Engine.clean(source), **Jq::Common::Spec.parse_options)
  end

  # GenerateAST's tree for the source, with the brackets that only group
  # unwrapped, as the representation sees it (see Engine::PrepareFile).
  def generate_ast(source) = Jq::Common::Spec.unwrap_brackets(Jq::Common::GenerateAST.(parse(source)))

  # The tree after GenerateAST and the engine's dropping of imports (see
  # Engine::PrepareFile).
  def prepare(source) = Rosetta::Engine::PrepareFile.(Jq::Common::Spec, source)

  def write(tree) = Rosetta::Engine::Serialize.(tree)
end
