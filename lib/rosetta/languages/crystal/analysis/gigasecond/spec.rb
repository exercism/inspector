# docs/analysis.md defines the helpers in this file.
module Rosetta::Languages::Crystal::Analysis
  class Gigasecond < Common
    def call
      check_for_power_of_ten!
    end

    private
    # A gigasecond is 10 ** 9 seconds, which Crystal can write as `1e9`.
    def check_for_power_of_ten!
      power = find(tree, "10 ** 9", "10.0 ** 9")
      informative!("crystal.gigasecond.pow", value: "#{text_of(power[:receiver])} ** 9") if power
    end
  end
end
