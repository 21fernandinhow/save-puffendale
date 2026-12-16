require "test_helper"

class TaskListTest < ActiveSupport::TestCase
  setup do
    @task_list = task_lists(:alice_groceries)
    @user = users(:alice)
  end

  test "fixture is valid" do
    assert @task_list.valid?
  end

  test "requires name" do
    @task_list.name = ""
    assert_not @task_list.valid?
    assert @task_list.errors.added?(:name, :blank)
  end

  test "requires user" do
    @task_list.user = nil
    assert_not @task_list.valid?
  end

  test "new list goes to the end of the user's lists" do
    list = @user.task_lists.create!(name: "Estudos")
    assert_equal 2, list.position
  end

  test "first list of a user gets position zero" do
    user = User.create!(name: "Carol", email: "carol@example.com", password: FIXTURE_PASSWORD)
    list = user.task_lists.create!(name: "Primeira")
    assert_equal 0, list.position
  end

  test "position ignores other users' lists" do
    3.times { |i| users(:bob).task_lists.create!(name: "Extra #{i}") }
    list = @user.task_lists.create!(name: "Estudos")
    assert_equal 2, list.position
  end

  test "lists are ordered by position" do
    task_lists(:alice_work).update!(position: -1)
    assert_equal %w[Trabalho Mercado], @user.task_lists.map(&:name)
  end

  test "tasks are ordered by most recently updated first" do
    assert_equal [ tasks(:buy_bread), tasks(:buy_milk) ], @task_list.tasks.to_a
  end

  test "destroying list destroys its tasks" do
    assert_difference -> { Task.count }, -2 do
      @task_list.destroy
    end
  end
end
