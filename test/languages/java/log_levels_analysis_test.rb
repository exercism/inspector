require_relative "stage_helper"

class JavaLogLevelsAnalysisTest < Minitest::Test
  include JavaAnalysis

  def test_reusing_the_methods_gets_no_comment
    assert_empty analyse(<<~JAVA)
      public static String reformat(String logLine) { return message(logLine) + " (" + logLevel(logLine) + ")"; }
    JAVA
  end

  def test_redoing_the_message_and_level
    assert_equal [["java.general.reuse_code", { callingMethod: "reformat", methodToCall: "message" }],
                  ["java.general.reuse_code", { callingMethod: "reformat", methodToCall: "logLevel" }]],
      analyse("public static String reformat(String logLine) { return logLine.substring(9).trim(); }")
  end

  def test_string_format
    assert_equal ["java.general.prefer_string_concatenation"],
      analyse(<<~JAVA)
        public static String reformat(String logLine) { return String.format("%s (%s)", message(logLine), logLevel(logLine)); }
      JAVA
    assert_equal ["java.general.prefer_string_concatenation"],
      analyse("public static String reformat(String logLine) { return \"%s (%s)\".formatted(message(logLine), logLevel(logLine)); }")
  end

  private
  def analyse(body) = comments("log-levels", "public class LogLevels {\n#{body}\n}\n")
end
