require_relative "stage_helper"

class JavaScriptResistorColorAnalysisTest < Minitest::Test
  include JavaScriptAnalysis

  COLORS = "export const COLORS = ['black', 'brown', 'red'];\n\n".freeze

  def test_the_exemplar_gets_no_comment
    assert_empty analyse("export const colorCode = (color) => COLORS.indexOf(color);")
  end

  def test_includes_ends_the_analysis
    source = "export const colorCode = (color) => (COLORS.includes(color) ? COLORS.indexOf(color.toLowerCase()) : -1);"
    assert_equal ["javascript.resistor-color.use_implicit_includes"], analyse(source)
    assert_equal ["essential"], types(source)
  end

  def test_lower_case
    assert_equal ["javascript.resistor-color.dont_normalise_inputs"],
      analyse("export const colorCode = (color) => COLORS.indexOf(color.toLowerCase());")
  end

  def test_extra_parameters
    source = "export const colorCode = (color, colors = COLORS) => colors.indexOf(color);"
    assert_equal ["javascript.resistor-color.signature_not_optimal"], analyse(source)
    assert_equal ["essential"], types(source)
  end

  def test_find_index
    source = "export const colorCode = (color) => COLORS.findIndex((c) => c === color);"
    assert_equal [["javascript.resistor-color.use_index_of", { current: ".findIndex(...)" }]], analyse(source)
    assert_equal ["essential"], types(source)
  end

  def test_a_loop
    assert_equal [["javascript.resistor-color.use_array_comprehensions", { current: ".forEach(...)" }]],
      analyse("export function colorCode(color) {\n  let code;\n  COLORS.forEach((c, i) => {\n" \
              "    if (c === color) code = i;\n  });\n  return code;\n}")
    source = "export function colorCode(color) {\n  for (let i = 0; i < COLORS.length; i++) {\n" \
             "    if (COLORS[i] === color) return i;\n  }\n}"
    assert_equal [["javascript.resistor-color.use_array_comprehensions", { current: "for(...) { }" }]], analyse(source)
    assert_equal ["essential"], types(source)
  end

  def test_an_export_list
    constant = "const COLORS = ['black', 'brown'];"
    inline = ["javascript.resistor-color.export_inline",
              { "method.signature": "const colorCode = (color) => ...", "constant.signature": constant }]
    assert_equal [inline],
      comments("resistor-color", "#{constant}\nconst colorCode = (color) => COLORS.indexOf(color);\nexport { COLORS, colorCode };")
    assert_equal ["informative"],
      comment_types("resistor-color", "#{constant}\nexport function colorCode(color) { return COLORS.indexOf(color); }\n" \
                                      "export { COLORS };")
  end

  private
  def analyse(source) = comments("resistor-color", COLORS + source)
  def types(source) = comment_types("resistor-color", COLORS + source)
end
