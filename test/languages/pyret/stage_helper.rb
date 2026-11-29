require "test_helper"

# Runs Pyret's stages by hand, for the tests of each stage.
module PyretStages
  Pyret = Rosetta::Languages::Pyret

  def parse(source)
    Rosetta::Engine::Grammar["pyret"].parse(Rosetta::Engine.clean(source), **Pyret::Common::Spec.parse_options)
  end

  # GenerateAST's tree for the source, with the brackets that only group
  # unwrapped, as the representation sees it (see Engine::PrepareFile).
  def generate_ast(source) = Pyret::Common::Spec.unwrap_brackets(Pyret::Common::GenerateAST.(parse(source)))

  # The tree after GenerateAST and the engine's dropping of imports (see
  # Engine::PrepareFile).
  def prepare(source) = Rosetta::Engine::PrepareFile.(Pyret::Common::Spec, source)

  def write(tree) = Rosetta::Engine::Serialize.(tree)
end
