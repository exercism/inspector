require "test_helper"

# Runs JavaScript's stages by hand, for the tests of each stage.
module JavaScriptStages
  JavaScript = Rosetta::Languages::JavaScript

  def parse(source) = Rosetta::Engine::Grammar["javascript"].parse(Rosetta::Engine.clean(source))

  # GenerateAST's tree for the source, with the brackets that only group
  # unwrapped, as the representation sees it (see Engine::PrepareFile).
  def generate_ast(source) = JavaScript::Common::Spec.unwrap_brackets(JavaScript::Common::GenerateAST.(parse(source)))

  # The tree after GenerateAST, the engine's dropping of imports and
  # Normalise (see Engine::PrepareFile).
  def prepare(source) = Rosetta::Engine::PrepareFile.(JavaScript::Common::Spec, source)

  def write(tree) = Rosetta::Engine::Serialize.(tree)
end

# Runs JavaScript's analysis for an exercise, for the tests of its checks.
module JavaScriptAnalysis
  # Each comment as its key, with its params if it has any.
  def comments(slug, source, track: "javascript", file: "solution.js")
    analysis_comments(slug, source, track:, file:).map do |comment|
      comment[:params] ? [comment[:comment], comment[:params]] : comment[:comment]
    end
  end

  # Each comment's type, such as "essential".
  def comment_types(slug, source, track: "javascript", file: "solution.js")
    analysis_comments(slug, source, track:, file:).map { |comment| comment[:type] }
  end

  private
  def analysis_comments(slug, source, track: "javascript", file: "solution.js")
    analysis = Rosetta::Generate.(track, { file => source }, outputs: %i[analysis], exercise_slug: slug)[:analysis]
    analysis.fetch(:comments)
  end
end
