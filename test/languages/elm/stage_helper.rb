require "test_helper"

# Runs Elm's stages by hand, for the tests of each stage.
module ElmStages
  Elm = Rosetta::Languages::Elm

  def parse(source) = Rosetta::Engine::Grammar["elm"].parse(Rosetta::Engine.clean(source))

  # GenerateAST's tree for the source, with the brackets that only group
  # unwrapped, as the representation sees it (see Engine::PrepareFile).
  def generate_ast(source) = Elm::Common::Spec.unwrap_brackets(Elm::Common::GenerateAST.(parse(source)))

  # The tree after GenerateAST, the engine's dropping of imports and
  # Normalise (see Engine::PrepareFile).
  def prepare(source) = Rosetta::Engine::PrepareFile.(Elm::Common::Spec, source)

  def write(tree) = Rosetta::Engine::Serialize.(tree)

  # The code as the body of a function in a module.
  def wrap(body) = "module M exposing (f)\n\nf x y =\n#{body.gsub(/^/, '    ')}\n"
end

# Runs Elm's analysis for an exercise, for the tests of its checks.
module ElmAnalysis
  # The key of each comment.
  def comments(slug, source)
    analysis = Rosetta::Generate.("elm", { "src/Solution.elm" => source }, outputs: [:analysis], exercise_slug: slug)[:analysis]
    analysis.fetch(:comments).map { |comment| comment[:comment] }
  end

  # The comments on the code, as the body of a module that exposes
  # everything.
  def analyse(code) = comments(slug, "module Solution exposing (..)\n\n#{code}\n")
end
