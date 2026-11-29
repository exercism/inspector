# docs/analysis.md defines the helpers in this file.
# The exercise teaches behaviours. The stub defines the behaviour
# DancingDots.Animation, with a default `init/1`, and the student writes
# modules that implement it.
module Rosetta::Languages::Elixir::Analysis
  class DancingDots < Common
    guard_impl! "init", "handle_frame", impl: ["@impl DancingDots.Animation", "@impl Animation"], skip: "DancingDots.Animation",
      comment: "elixir.dancing-dots.annotate_impl_animation"
    guard_common_checks!

    def call
      check_for_reimplemented_init!
    end

    private
    # Flicker's `init/1` only needs to return its options, which the
    # behaviour's default `init/1` already does.
    def check_for_reimplemented_init!
      flicker = modules.find { |name, _| name == "DancingDots.Flicker" }&.last.to_a
      essential!("elixir.dancing-dots.do_not_reimplement_init") if flicker.any? { |definition| one_line_init?(definition) }
    end

    def one_line_init?(definition)
      function_name(definition) == "init" && arity(definition) == 1 && body(definition)&.named_children&.one?
    end
  end
end
