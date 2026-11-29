require_relative "stage_helper"

class ElixirDancingDotsAnalysisTest < Minitest::Test
  include ElixirAnalysis

  BEHAVIOUR = <<~ELIXIR.freeze
    defmodule DancingDots.Animation do
      @callback init(opts) :: {:ok, opts}
      defmacro __using__(_) do
        quote do
          @behaviour DancingDots.Animation
          def init(opts), do: {:ok, opts}
          defoverridable init: 1
        end
      end
    end
  ELIXIR

  def test_annotated_callbacks_get_no_comment
    assert_empty analyse("@impl DancingDots.Animation\ndef handle_frame(dot, _, _), do: dot")
  end

  def test_a_callback_without_impl
    assert_equal ["elixir.dancing-dots.annotate_impl_animation"], analyse("def handle_frame(dot, _, _), do: dot")
  end

  def test_reimplementing_init_in_flicker
    assert_equal ["elixir.dancing-dots.do_not_reimplement_init"],
      analyse("@impl DancingDots.Animation\ndef init(opts), do: {:ok, opts}\n" \
              "@impl DancingDots.Animation\ndef handle_frame(dot, _, _), do: dot")
  end

  private
  def analyse(body)
    comments("dancing-dots",
"#{BEHAVIOUR}\ndefmodule DancingDots.Flicker do\n  use DancingDots.Animation\n#{body.gsub(/^(?=.)/, '  ')}\nend\n")
  end
end
