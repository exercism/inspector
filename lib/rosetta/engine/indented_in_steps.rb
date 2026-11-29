module Rosetta::Engine
  # Says whether the source is indented with spaces, in steps of the width:
  # each line that isn't blank is indented by a multiple of the width, and at
  # most one step more than the line before it. A line can step back by
  # several steps at once, such as an `end` that closes two blocks. An
  # analysis uses it to check layout (see ExerciseAnalysis).
  #
  # "a\n  b\n    c\nd" is indented in steps of 2, and "a\n    b", "a\n   b"
  # and "a\n\tb" aren't.
  class IndentedInSteps
    include Mandate

    initialize_with :source, :width

    def call
      lines = source.lines.grep_v(/\A\s*\z/)
      return false if lines.any? { |line| line[/\A[ \t]*/].include?("\t") }

      indents = lines.map { |line| line[/\A */].size }
      indents.all? { |indent| (indent % width).zero? } && indents.each_cons(2).all? { |before, after| after - before <= width }
    end
  end
end
