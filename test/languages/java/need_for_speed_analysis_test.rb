require_relative "stage_helper"

class JavaNeedForSpeedAnalysisTest < Minitest::Test
  include JavaAnalysis

  def test_comparisons_get_no_comment
    assert_empty comments("need-for-speed", <<~JAVA)
      class NeedForSpeed {
          public boolean batteryDrained() { return battery < batteryDrain; }
      }

      class RaceTrack {
          public boolean canFinishRace(NeedForSpeed car) { return car.distancePerCharge() >= distance; }
      }
    JAVA
  end

  def test_a_conditional_in_battery_drained
    assert_equal ["java.need-for-speed.avoid_conditional_logic"],
      comments("need-for-speed", <<~JAVA)
        class NeedForSpeed { public boolean batteryDrained() { return battery < batteryDrain ? true : !true; } }
      JAVA
    assert_equal ["java.need-for-speed.avoid_conditional_logic"],
      comments("need-for-speed", <<~JAVA)
        class NeedForSpeed { public boolean batteryDrained() { if (battery < batteryDrain) { return true; } return false; } }
      JAVA
  end

  def test_a_loop_in_can_finish_race
    assert_equal ["java.need-for-speed.avoid_loops"],
      comments("need-for-speed", <<~JAVA)
        class RaceTrack { public boolean canFinishRace(NeedForSpeed car) { while (!car.batteryDrained()) { car.drive(); } return car.distanceDriven() >= distance; } }
      JAVA
  end
end
