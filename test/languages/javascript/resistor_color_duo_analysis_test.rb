require_relative "stage_helper"

class JavaScriptResistorColorDuoAnalysisTest < Minitest::Test
  include JavaScriptAnalysis

  COLORS = "const COLORS = ['black', 'brown', 'red'];\nconst colorCode = (color) => COLORS.indexOf(color);\n\n".freeze

  def test_the_exemplar_gets_no_comment
    assert_empty analyse("export const decodedValue = ([tens, ones]) => colorCode(tens) * 10 + colorCode(ones);")
  end

  def test_parse_int
    assert_includes analyse("export const decodedValue = ([tens, ones]) => parseInt(`${colorCode(tens)}${colorCode(ones)}`);"),
      "javascript.resistor-color-duo.prefer_number_over_parse"
  end

  def test_extra_parameters
    source = "export const decodedValue = ([tens, ones], base = 10) => colorCode(tens) * base + colorCode(ones);"
    assert_equal ["javascript.resistor-color-duo.signature_not_optimal"], analyse(source)
    assert_equal ["essential"], types(source)
  end

  def test_a_loop
    assert_includes analyse("export function decodedValue(colors) {\n  let value = 0;\n" \
                            "  for (const color of colors.slice(0, 2)) value = value * 10 + colorCode(color);\n" \
                            "  return value;\n}"),
      ["javascript.resistor-color-duo.use_array_comprehensions", { current: "for(...) { }" }]
  end

  def test_a_string_of_digits
    assert_equal ["javascript.resistor-color-duo.use_math_instead_of_type_juggling"],
      analyse("export const decodedValue = ([tens, ones]) => Number(`${colorCode(tens)}${colorCode(ones)}`);")
    assert_empty analyse("export const decodedValue = (colors) => Number(colors.slice(0, 2).map(colorCode).join(''));")
  end

  def test_indexes_into_the_parameter
    assert_equal [["javascript.resistor-color-duo.destructuring_in_parameter", { parameter: "colors" }]],
      analyse("export const decodedValue = (colors) => colorCode(colors[0]) * 10 + colorCode(colors[1]);")
  end

  def test_a_list_in_the_function
    extracted = ["javascript.resistor-color-duo.prefer_extracted_top_level_constant",
                 { name: "CODES", value: "...", "method.signature": "function decodedValue([tens, ones]) ..." }]
    assert_equal [extracted], analyse("export function decodedValue([tens, ones]) {\n  const CODES = ['black', 'brown', 'red'];\n" \
                                      "  return CODES.indexOf(tens) * 10 + CODES.indexOf(ones);\n}")
    assert_equal ["actionable"], types("export function decodedValue([tens, ones]) {\n  const CODES = { black: 0, brown: 1 };\n" \
                                       "  return CODES[tens] * 10 + CODES[ones];\n}")
  end

  def test_an_export_list
    inline = ["javascript.resistor-color-duo.export_inline", { "method.signature": "const decodedValue = ([tens, ones]) => ..." }]
    assert_equal [inline], analyse("const decodedValue = ([tens, ones]) => colorCode(tens) * 10 + colorCode(ones);\n" \
                                   "export { decodedValue };")
    assert_equal ["informative"], types("const decodedValue = ([tens, ones]) => colorCode(tens) * 10 + colorCode(ones);\n" \
                                        "export { decodedValue };")
  end

  private
  def analyse(source) = comments("resistor-color-duo", COLORS + source)
  def types(source) = comment_types("resistor-color-duo", COLORS + source)
end
