require "test_helper"

# Runs Python's stages by hand, for the tests of each stage.
module PythonStages
  Python = Rosetta::Languages::Python

  def parse(source)
    Rosetta::Engine::Grammar["python"].parse(Rosetta::Engine.clean(source), **Python::Common::Spec.parse_options)
  end

  # GenerateAST's tree for the source, with the brackets that only group
  # unwrapped, as the representation sees it (see Engine::PrepareFile).
  def generate_ast(source) = Python::Common::Spec.unwrap_brackets(Python::Common::GenerateAST.(parse(source)))

  # The tree after GenerateAST, the engine's dropping of imports and
  # Normalise (see Engine::PrepareFile).
  def prepare(source) = Rosetta::Engine::PrepareFile.(Python::Common::Spec, source)

  def write(tree) = Rosetta::Engine::Serialize.(tree)
end

# Runs Python's analysis for an exercise, for the tests of its checks.
module PythonAnalysis
  # Each comment as its key, with its params if it has any.
  def comments(slug, source)
    analysis_comments(slug, source).map { |comment| comment[:params] ? [comment[:comment], comment[:params]] : comment[:comment] }
  end

  # Each comment's type, such as "essential".
  def comment_types(slug, source) = analysis_comments(slug, source).map { |comment| comment[:type] }

  private
  def analysis_comments(slug, source)
    analysis = Rosetta::Generate.("python", { "solution.py" => source }, outputs: %i[analysis], exercise_slug: slug)[:analysis]
    analysis.fetch(:comments)
  end
end
