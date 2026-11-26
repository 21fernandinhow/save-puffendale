require "test_helper"

class WeeklyMagicPointsDecayJobTest < ActiveJob::TestCase
  test "applies decay to every user" do
    users(:alice).update!(magic_points: 40, difficulty: "easy")

    WeeklyMagicPointsDecayJob.perform_now

    assert_equal 35, users(:alice).reload.magic_points # easy: -5
    assert_equal 50, users(:bob).reload.magic_points   # hard: -50
  end

  test "keeps users with zero points at zero" do
    WeeklyMagicPointsDecayJob.perform_now
    assert_equal 0, users(:alice).reload.magic_points
  end
end
