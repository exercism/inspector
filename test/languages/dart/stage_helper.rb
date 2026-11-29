require "test_helper"

# Runs Dart's stages by hand, for the tests of each stage.
module DartStages
  Dart = Rosetta::Languages::Dart

  def parse(source) = Rosetta::Engine::Grammar["dart"].parse(Rosetta::Engine.clean(source), **Dart::Common::Spec.parse_options)

  # GenerateAST's tree for the source, with the brackets that only group
  # unwrapped, as the representation sees it (see Engine::PrepareFile).
  def generate_ast(source) = Dart::Common::Spec.unwrap_brackets(Dart::Common::GenerateAST.(parse(source)))

  # The tree after GenerateAST and the engine's dropping of imports (see
  # Engine::PrepareFile).
  def prepare(source) = Rosetta::Engine::PrepareFile.(Dart::Common::Spec, source)

  def write(tree) = Rosetta::Engine::Serialize.(tree)

  def wrap(body) = "int f(int a, int b) {\n#{body}\n}\n"
end
