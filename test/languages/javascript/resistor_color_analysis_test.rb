require_relative "stage_helper"

class JavaScriptResistorColorAnalysisTest < Minitest::Test
  include JavaScriptAnalysis

  COLORS = "export const COLORS = ['black', 'brown', 'red'];\n\n".freeze

  def test_the_exemplar_gets_no_comment
    assert_empty analyse("export const colorCode = (color) => COLORS.indexOf(color);")
  end

  def test_includes
    assert_equal ["javascript.resistor-color.use_implicit_includes"],
      analyse("export const colorCode = (color) => (COLORS.includes(color) ? COLORS.indexOf(color) : -1);")
  end

  def test_lower_case
    assert_equal ["javascript.resistor-color.dont_normalise_inputs"],
      analyse("export const colorCode = (color) => COLORS.indexOf(color.toLowerCase());")
  end

  def test_extra_parameters
    assert_equal ["javascript.resistor-color.signature_not_optimal"],
      analyse("export const colorCode = (color, colors = COLORS) => colors.indexOf(color);")
  end

  def test_find_index
    assert_equal [["javascript.resistor-color.use_index_of", { current: ".findIndex(...)" }]],
      analyse("export const colorCode = (color) => COLORS.findIndex((c) => c === color);")
  end

  def test_a_loop
    assert_equal [["javascript.resistor-color.use_array_comprehensions", { current: ".forEach(...)" }]],
      analyse("export function colorCode(color) {\n  let code;\n  COLORS.forEach((c, i) => {\n" \
              "    if (c === color) code = i;\n  });\n  return code;\n}")
    assert_equal [["javascript.resistor-color.use_array_comprehensions", { current: "for(...) { }" }]],
      analyse("export function colorCode(color) {\n  for (let i = 0; i < COLORS.length; i++) {\n" \
              "    if (COLORS[i] === color) return i;\n  }\n}")
  end

  private
  def analyse(source) = comments("resistor-color", COLORS + source)
end
