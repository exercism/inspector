require_relative "stage_helper"

class JavaScriptTwoFerAnalysisTest < Minitest::Test
  include JavaScriptAnalysis

  def test_the_exemplar_gets_no_comment
    assert_empty analyse("export const twoFer = (name = 'you') => `One for ${name}, one for me.`")
    assert_empty analyse("export function twoFer(name = 'you') {\n  return `One for ${name}, one for me.`;\n}")
  end

  def test_the_stub_throw_left_after_the_return_ends_the_analysis
    source = "export function twoFer(name = 'you') {\n  return 'One for ' + name + ', one for me.';\n" \
             "  throw new Error('Remove this line and implement the function');\n}"
    assert_equal ["javascript.general.remove_stub_throw"], analyse(source)
    assert_equal ["essential"], types(source)
    assert_empty analyse("export function twoFer(name = 'you') {\n" \
                         "  if (name.length > 99) throw new Error('Please implement a shorter name');\n" \
                         "  return `One for ${name}, one for me.`;\n}")
  end

  def test_string_concatenation
    assert_equal ["javascript.general.prefer_templated_strings"],
      analyse("export const twoFer = (name = 'you') => 'One for ' + name + ', one for me.'")
    assert_empty analyse("export const twoFer = (name = 'you', count = 1) => `One for ${name}, one for me.${count + 1}`")
  end

  def test_loose_equality
    assert_includes analyse("export function twoFer(name) {\n  if (name == undefined) name = 'you';\n" \
                            "  return `One for ${name}, one for me.`;\n}"),
      "javascript.general.prefer_strict_equality"
    refute_includes analyse("export function twoFer(name) {\n  if (name === undefined) name = 'you';\n" \
                            "  return `One for ${name}, one for me.`;\n}"),
      "javascript.general.prefer_strict_equality"
  end

  def test_an_export_list
    assert_equal ["javascript.two-fer.export_inline"],
      analyse("const twoFer = (name = 'you') => `One for ${name}, one for me.`;\nexport { twoFer };")
  end

  def test_a_rest_parameter
    splat = ["javascript.general.unexpected_splat_args", { "splat-arg.name": "names", "parameter.type": "any" }]
    assert_equal [splat], analyse("export function twoFer(...names) {\n  return `One for ${names[0] ?? 'you'}, one for me.`;\n}")
  end

  def test_relying_on_a_falsy_parameter
    falsy = ["javascript.two-fer.optimise_explicity_default_value", { parameter: "name", maybe_undefined_expression: "name" }]
    assert_equal [falsy], analyse("export const twoFer = (name) => `One for ${name || 'you'}, one for me.`")
    assert_equal [falsy], analyse("export const twoFer = (name) => `One for ${name ?? 'you'}, one for me.`")
    assert_empty analyse("export const twoFer = (name = 'you') => `One for ${name || 'nobody'}, one for me.`")
  end

  def test_a_conditional_on_the_parameter
    default = ["javascript.two-fer.optimise_default_value", { parameter: "name" }]
    assert_equal [default], analyse("export function twoFer(name) {\n  if (!name) {\n    name = 'you';\n  }\n" \
                                    "  return `One for ${name}, one for me.`;\n}")
    assert_equal [default], analyse("export const twoFer = (name) => `One for ${name ? name : 'you'}, one for me.`")
    assert_equal [default], analyse("export function twoFer(name) {\n" \
                                    "  if (undefined === name) return 'One for you, one for me.';\n" \
                                    "  return `One for ${name}, one for me.`;\n}")
  end

  def test_a_conditional_on_something_else_gets_no_comment
    assert_empty analyse("export function twoFer(name = 'you') {\n  if (name.length > 10) return 'Too long';\n" \
                         "  return `One for ${name}, one for me.`;\n}")
    assert_empty analyse("export function twoFer(name) {\n  if (!name) name = 'you';\n" \
                         "  else if (name === 'me') name = 'myself';\n" \
                         "  return `One for ${name}, one for me.`;\n}")
  end

  private
  def analyse(source) = comments("two-fer", source)
  def types(source) = comment_types("two-fer", source)
end
