require "test_helper"

# Runs Go's stages by hand, for the tests of each stage.
module GoStages
  Go = Rosetta::Languages::Go

  def parse(source) = Rosetta::Engine::Grammar["go"].parse(Rosetta::Engine.clean(source))

  # GenerateAST's tree for the source, with the brackets that only group
  # unwrapped, as the representation sees it (see Engine::PrepareFile).
  def generate_ast(source) = Go::Common::Spec.unwrap_brackets(Go::Common::GenerateAST.(parse(source)))

  # The tree after GenerateAST, the engine's dropping of imports and
  # Normalise (see Engine::PrepareFile).
  def prepare(source) = Rosetta::Engine::PrepareFile.(Go::Common::Spec, source)

  def write(tree) = Rosetta::Engine::Serialize.(tree)

  # The source as the body of a function.
  def in_function(body) = "package p\n\nfunc F() {\n#{body}\n}\n"
end

# Runs Go's analysis for an exercise, for the tests of its checks.
module GoAnalysis
  Go = Rosetta::Languages::Go

  # The tree that the analysis sees (see Engine::Analyse).
  def analysis_tree(source)
    Go::Common::Spec.run_stage(:GenerateAST, Rosetta::Engine::Grammar["go"].parse(Rosetta::Engine.clean(source)))
  end

  # The tree of the expression, as the analysis sees it.
  def expression(code)
    tree = analysis_tree("package p\n\nvar _ = #{code}\n")
    tree.children.last.children.first[:value].named_children.first
  end

  # Each comment as its key, with its params if it has any.
  def comments(slug, source)
    analysis_comments(slug, source).map { |comment| comment[:params] ? [comment[:comment], comment[:params]] : comment[:comment] }
  end

  # Each comment's type, such as "essential".
  def comment_types(slug, source) = analysis_comments(slug, source).map { |comment| comment[:type] }

  private
  def analysis_comments(slug, source)
    analysis = Rosetta::Generate.("go", { "solution.go" => source }, outputs: %i[analysis], exercise_slug: slug)[:analysis]
    raise analysis.inspect unless analysis[:comments]

    analysis.fetch(:comments)
  end
end
