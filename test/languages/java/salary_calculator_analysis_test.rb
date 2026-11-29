require_relative "stage_helper"

class JavaSalaryCalculatorAnalysisTest < Minitest::Test
  include JavaAnalysis

  def test_the_exemplar_gets_no_comment
    assert_empty analyse(<<~JAVA)
      public double salaryMultiplier(int daysSkipped) { return daysSkipped < 5 ? 1.0 : 0.85; }
      public int bonusMultiplier(int productsSold) { return productsSold < 20 ? 10 : 13; }
      public double bonusForProductsSold(int productsSold) { return productsSold * bonusMultiplier(productsSold); }
      public double finalSalary(int daysSkipped, int productsSold) {
          double salary = 1000 * salaryMultiplier(daysSkipped) + bonusForProductsSold(productsSold);
          return salary > 2000 ? 2000 : salary;
      }
    JAVA
  end

  def test_a_method_without_a_ternary
    assert_equal [["java.salary-calculator.use_ternary_operators", { inMethod: "bonusMultiplier" }]],
      analyse("public int bonusMultiplier(int productsSold) { if (productsSold < 20) { return 10; } return 13; }")
  end

  def test_redoing_the_bonus
    assert_equal [["java.general.reuse_code", { callingMethod: "bonusForProductsSold", methodToCall: "bonusMultiplier" }]],
      analyse("public double bonusForProductsSold(int productsSold) { return productsSold * (productsSold < 20 ? 10 : 13); }")
  end

  def test_redoing_the_salary
    assert_equal [["java.general.reuse_code", { callingMethod: "finalSalary", methodToCall: "salaryMultiplier" }],
                  ["java.general.reuse_code", { callingMethod: "finalSalary", methodToCall: "bonusForProductsSold" }]],
      analyse("public double finalSalary(int daysSkipped, int productsSold) { return daysSkipped < 5 ? 1000 : 850; }")
  end

  private
  def analyse(body) = comments("salary-calculator", "public class SalaryCalculator {\n#{body}\n}\n")
end
