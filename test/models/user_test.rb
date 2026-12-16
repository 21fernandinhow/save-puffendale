require "test_helper"

class UserTest < ActiveSupport::TestCase
  setup do
    @user = users(:alice)
  end

  # Validations

  test "fixture is valid" do
    assert @user.valid?
  end

  test "requires name" do
    @user.name = ""
    assert_not @user.valid?
    assert @user.errors.added?(:name, :blank)
  end

  test "requires email" do
    @user.email = ""
    assert_not @user.valid?
  end

  test "requires unique email" do
    other = User.new(name: "Outra", email: @user.email, password: FIXTURE_PASSWORD)
    assert_not other.valid?
    assert other.errors.added?(:email, :taken, value: @user.email)
  end

  # Difficulty

  test "new user defaults to normal difficulty" do
    assert_equal "normal", User.new.difficulty
  end

  test "new user keeps explicit difficulty" do
    assert_equal "hard", User.new(difficulty: "hard").difficulty
  end

  test "default difficulty does not overwrite persisted value" do
    assert_equal "hard", User.find(users(:bob).id).difficulty
  end

  test "rejects unknown difficulty" do
    @user.difficulty = "impossivel"
    assert_not @user.valid?
    assert @user.errors.added?(:difficulty, :inclusion, value: "impossivel")
  end

  test "allows nil difficulty for legacy users" do
    @user.difficulty = nil
    assert @user.valid?
  end

  # Weekly decay

  test "weekly decay amount follows difficulty" do
    assert_equal 5, User.new(difficulty: "easy").weekly_decay_amount
    assert_equal 25, User.new(difficulty: "normal").weekly_decay_amount
    assert_equal 50, User.new(difficulty: "hard").weekly_decay_amount
  end

  test "weekly decay amount falls back to normal when difficulty is nil" do
    @user.difficulty = nil
    assert_equal 25, @user.weekly_decay_amount
  end

  test "apply_weekly_decay! subtracts decay amount" do
    bob = users(:bob) # hard, 100 points
    bob.apply_weekly_decay!
    assert_equal 50, bob.reload.magic_points
  end

  test "apply_weekly_decay! never goes below zero" do
    @user.update!(magic_points: 10) # normal decay is 25
    @user.apply_weekly_decay!
    assert_equal 0, @user.reload.magic_points
  end

  test "apply_weekly_decay! does nothing when user has no points" do
    assert_no_changes -> { @user.reload.updated_at } do
      @user.apply_weekly_decay!
    end
    assert_equal 0, @user.magic_points
  end

  # Achievements

  test "no achievements with zero points" do
    assert_empty @user.unlocked_achievements
  end

  test "no achievements when magic_points is nil" do
    @user.magic_points = nil
    assert_empty @user.unlocked_achievements
  end

  test "unlocks achievements up to current points" do
    @user.magic_points = 50
    unlocked = @user.unlocked_achievements
    assert_equal [ 10, 20, 30, 50 ], unlocked.map { |a| a[:points_required] }
  end

  test "unlocks every achievement at max points" do
    @user.magic_points = User::ACHIEVEMENTS.last[:points_required]
    assert_equal User::ACHIEVEMENTS.size, @user.unlocked_achievements.size
  end

  # Associations

  test "destroying user destroys task lists and tasks" do
    assert_difference -> { TaskList.count } => -2, -> { Task.count } => -2 do
      @user.destroy
    end
  end
end
