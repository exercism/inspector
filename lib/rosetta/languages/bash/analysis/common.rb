# docs/analysis.md defines the helpers in this file.
module Rosetta::Languages::Bash::Analysis
  class Common < Rosetta::Engine::ExerciseAnalysis
    ### Guards ###

    # Each guard turns on one of the checks below for the exercise. The
    # checks run before the exercise's `call`.
    class << self
      # Every stub starts with comments that end with this line, and asks the
      # student to remove them.
      def guard_leftover_boilerplate! = guards << [:check_for_leftover_boilerplate!]

      # A comment if the solution runs one of the commands, with any
      # arguments or redirects. A function of the same name, defined in the
      # solution, runs in place of the command, so calling it doesn't count.
      #   guard_avoids_commands! "rev", comment: "bash.reverse-string.uses_rev"
      def guard_avoids_commands!(*names, comment:) = guards << [:check_avoids_commands!, names, comment]
    end

    BOILERPLATE = "# *** PLEASE REMOVE THESE COMMENTS BEFORE SUBMITTING YOUR SOLUTION ***".freeze

    private
    ### Checks ###

    # The analysis's tree has no comments, so this check reads the source.
    def check_for_leftover_boilerplate!
      actionable!("bash.general.boilerplate_comment") if source.lines.any? { |line| line.chomp == BOILERPLATE }
    end

    def check_avoids_commands!(names, key)
      names -= function_names
      actionable!(key) if commands.any? { |command| names.include?(command[:name]&.text) }
    end

    ### Questions ###

    def commands
      found = []
      tree.each_descendant { |node| found << node if node.type == "command" }
      found
    end

    def function_names
      found = []
      tree.each_descendant { |node| found << node[:name].text if node.type == "function_definition" }
      found
    end
  end
end
