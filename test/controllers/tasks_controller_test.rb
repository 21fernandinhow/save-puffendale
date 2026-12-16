require "test_helper"

class TasksControllerTest < ActionDispatch::IntegrationTest
  setup do
    @alice = users(:alice)
    @task_list = task_lists(:alice_groceries)
    @task = tasks(:buy_milk)
    sign_in @alice
  end

  test "requires login" do
    sign_out @alice
    post task_list_tasks_path(@task_list), params: { task: { name: "Ovos" } }
    assert_redirected_to new_user_session_path
  end

  # Create

  test "creates task in own list" do
    assert_difference -> { @task_list.tasks.count }, 1 do
      post task_list_tasks_path(@task_list), params: { task: { name: "Ovos" } }
    end

    assert_redirected_to task_list_path(@task_list)
    assert_equal "Task criada com sucesso!", flash[:notice]
  end

  test "does not create task without name" do
    assert_no_difference -> { Task.count } do
      post task_list_tasks_path(@task_list), params: { task: { name: "   " } }
    end

    assert_response :unprocessable_entity
    assert_select "#tasklist-name-display", text: "Mercado"
    assert_select ".alert-error", text: "O nome da tarefa não pode ficar em branco."
  end

  test "cannot create task in another user's list" do
    assert_no_difference -> { Task.count } do
      post task_list_tasks_path(task_lists(:bob_chores)), params: { task: { name: "Invasão" } }
    end

    assert_response :not_found
  end

  # Update

  test "completing task gives magic points" do
    assert_difference -> { @alice.reload.magic_points }, 10 do
      patch task_list_task_path(@task_list, @task), params: { task: { completed: "1" } }
    end

    assert_redirected_to task_list_path(@task_list)
    assert_response :see_other
    assert @task.reload.completed
  end

  test "renames task" do
    patch task_list_task_path(@task_list, @task), params: { task: { name: "Comprar café" } }

    assert_equal "Comprar café", @task.reload.name
  end

  test "does not save blank name" do
    patch task_list_task_path(@task_list, @task), params: { task: { name: "" } }

    assert_response :unprocessable_entity
    assert_equal "Comprar leite", @task.reload.name
  end

  test "cannot update another user's task" do
    bob_task = tasks(:wash_dishes)

    patch task_list_task_path(task_lists(:bob_chores), bob_task), params: { task: { completed: "1" } }

    assert_response :not_found
    assert_not bob_task.reload.completed
  end

  test "cannot update another user's task through own list" do
    bob_task = tasks(:wash_dishes)

    patch task_list_task_path(@task_list, bob_task), params: { task: { completed: "1" } }

    assert_response :not_found
    assert_not bob_task.reload.completed
  end

  # Destroy

  test "destroys task" do
    assert_difference -> { Task.count }, -1 do
      delete task_list_task_path(@task_list, @task)
    end

    assert_redirected_to task_list_path(@task_list)
    assert_response :see_other
  end

  test "cannot destroy another user's task" do
    assert_no_difference -> { Task.count } do
      delete task_list_task_path(task_lists(:bob_chores), tasks(:wash_dishes))
    end

    assert_response :not_found
  end
end
