module Rosetta::Engine
  # A language's analysis output is a module called Analysis, beside the
  # language's Common module, in the language's `analysis/` folder. Its
  # settings are a class called Spec that subclasses this one, such as
  # Ruby::Analysis::Spec, and declare the analysis's version. Beside the
  # Spec are a Normalise stage that only the analysis runs, the language's
  # Common class with the helpers shared by every exercise, and a folder
  # for each exercise, such as `analysis/two_fer/` for two-fer. The folder's
  # `spec.rb` holds the exercise's analysis, such as Ruby::Analysis::TwoFer
  # (see ExerciseAnalysis), and its `comments/` folder holds the text of
  # each comment. An exercise without a folder gets the language's
  # GeneralExercise, in `analysis/general_exercise.rb`, which holds the
  # checks that suit any exercise. Any other file in `analysis/` holds a
  # command that the checks call, such as C#'s `type_of.rb` for
  # CSharp::Analysis::TypeOf.
  class Analysis
    SHARED_FILES = { Normalise: "normalise", Common: "common", GeneralExercise: "general_exercise" }.freeze

    class << self
      # Ruby calls this when a language defines its Analysis::Spec. The
      # engine then finds the analysis's shared classes and each exercise's
      # analysis in its folder (see AutoloadFiles).
      def inherited(spec)
        super
        folder = File.join(Rosetta::Engine.folder_of(Rosetta::Engine.language_module(spec)), "analysis")
        exercises = Dir[File.join(folder, "*", "spec.rb")].map { |path| File.basename(File.dirname(path)) }
        exercises.each { |exercise| spec.exercises[exercise.tr("_", "-")] = class_name(exercise) }
        commands = Dir[File.join(folder, "*.rb")].map { |path| File.basename(path, ".rb") } - SHARED_FILES.values - ["spec"]
        AutoloadFiles.(Rosetta::Engine.output_module(spec), folder,
          SHARED_FILES.merge(commands.to_h { |command| [class_name(command), command] }).
            merge(exercises.to_h { |exercise| [class_name(exercise), "#{exercise}/spec"] }))
      end

      # The Spec of the language, such as Ruby::Common::Spec.
      def language = Rosetta::Engine.language_module(self)::Common::Spec

      # The analysis's version. Bump it whenever the comments on any
      # solution could change, so the website knows to analyse the track's
      # solutions again.
      def version(number = nil)
        return @version unless number
        raise ArgumentError, "A version must be from 1 to 32767" unless (1..32_767).cover?(number)

        @version = number
      end

      # The class name of each exercise's analysis, by the exercise's slug.
      def exercises = @exercises ||= {}

      # The analysis of the exercise, such as Ruby::Analysis::TwoFer for
      # two-fer. An exercise without its own analysis gets the language's
      # GeneralExercise, or nil if the language has none.
      def analysis_for(exercise_slug)
        analyses = Rosetta::Engine.output_module(self)
        name = exercises[exercise_slug]
        return analyses.const_get(name, false) if name

        analyses.const_get(:GeneralExercise, false) if analyses.const_defined?(:GeneralExercise, false)
      end

      # Runs the analysis's stage with this name on the tree, and returns
      # the new tree (see Engine.run_stage).
      def run_stage(name, tree) = Rosetta::Engine.run_stage(Rosetta::Engine.output_module(self), name, tree)

      private
      # two_fer  ->  TwoFer
      def class_name(file) = file.split("_").map(&:capitalize).join.to_sym
    end
  end
end
