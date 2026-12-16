require "test_helper"

class TaskTest < ActiveSupport::TestCase
  setup do
    @task = tasks(:buy_milk)
    @user = users(:alice)
  end

  test "fixture is valid" do
    assert @task.valid?
  end

  test "requires name" do
    @task.name = ""
    assert_not @task.valid?
    assert @task.errors.added?(:name, :blank)
  end

  test "requires task list" do
    @task.task_list = nil
    assert_not @task.valid?
  end

  test "completed defaults to false" do
    assert_equal false, Task.new.completed
  end

  test "completing a task gives 10 magic points" do
    assert_difference -> { @user.reload.magic_points }, 10 do
      @task.update!(completed: true)
    end
  end

  test "uncompleting a task removes 10 magic points" do
    @user.update!(magic_points: 30)
    task = tasks(:buy_bread)

    assert_difference -> { @user.reload.magic_points }, -10 do
      task.update!(completed: false)
    end
  end

  test "uncompleting a task never takes magic points below zero" do
    task = tasks(:buy_bread) # completed, alice has 0 points

    task.update!(completed: false)

    assert_equal 0, @user.reload.magic_points
  end

  test "renaming a task does not change magic points" do
    assert_no_difference -> { @user.reload.magic_points } do
      @task.update!(name: "Comprar leite sem lactose")
    end
  end

  test "creating a completed task does not give magic points" do
    assert_no_difference -> { @user.reload.magic_points } do
      task_lists(:alice_groceries).tasks.create!(name: "Nova", completed: true)
    end
  end
end
