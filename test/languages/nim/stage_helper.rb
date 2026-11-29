require "test_helper"

# Runs Nim's stages by hand, for the tests of each stage.
module NimStages
  Nim = Rosetta::Languages::Nim

  def parse(source) = Rosetta::Engine::Grammar["nim"].parse(Rosetta::Engine.clean(source), **Nim::Common::Spec.parse_options)

  # GenerateAST's tree for the source, with the brackets that only group
  # unwrapped, as the representation sees it (see Engine::PrepareFile).
  def generate_ast(source) = Nim::Common::Spec.unwrap_brackets(Nim::Common::GenerateAST.(parse(source)))

  # The tree after GenerateAST and Normalise (see Engine::PrepareFile).
  def prepare(source) = Rosetta::Engine::PrepareFile.(Nim::Common::Spec, source)

  def write(tree) = Rosetta::Engine::Serialize.(tree)

  # The code as the body of a proc.
  def wrap(body) = "proc f(x: int, y: int): int =\n#{body.gsub(/^/, '  ')}\n"
end
