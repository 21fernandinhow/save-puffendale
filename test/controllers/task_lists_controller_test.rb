require "test_helper"

class TaskListsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @alice = users(:alice)
    @own_list = task_lists(:alice_groceries)
    @other_list = task_lists(:bob_chores)
  end

  test "requires login" do
    get task_list_path(@own_list)
    assert_redirected_to new_user_session_path
  end

  # Create

  test "creates list for current user" do
    sign_in @alice

    assert_difference -> { @alice.task_lists.count }, 1 do
      post task_lists_path, params: { task_list: { name: "Estudos" } }
    end

    assert_redirected_to home_path
    assert_equal "Lista de tarefas criada com sucesso!", flash[:notice]
  end

  test "create ignores user_id param" do
    sign_in @alice

    post task_lists_path, params: { task_list: { name: "Estudos", user_id: users(:bob).id } }

    assert_equal @alice, TaskList.unscoped.order(:id).last.user
  end

  test "does not create list without name" do
    sign_in @alice

    assert_no_difference -> { TaskList.count } do
      post task_lists_path, params: { task_list: { name: "" } }
    end

    assert_redirected_to home_path
    assert_equal "Erro ao criar lista de tarefas :/", flash[:alert]
  end

  # Show

  test "shows own list with its tasks" do
    sign_in @alice

    get task_list_path(@own_list)

    assert_response :success
    assert_select "#tasklist-name-display", text: "Mercado"
    assert_select "input[value=?]", "Comprar leite"
  end

  test "cannot show another user's list" do
    sign_in @alice

    get task_list_path(@other_list)

    assert_redirected_to home_path
    assert_equal "Acesso negado.", flash[:alert]
  end

  # Update

  test "renames own list" do
    sign_in @alice

    patch task_list_path(@own_list), params: { task_list: { name: "Feira" } }

    assert_redirected_to task_list_path(@own_list)
    assert_response :see_other
    assert_equal "Feira", @own_list.reload.name
  end

  test "cannot rename another user's list" do
    sign_in @alice

    patch task_list_path(@other_list), params: { task_list: { name: "Hackeado" } }

    assert_redirected_to home_path
    assert_equal "Casa", @other_list.reload.name
  end

  test "does not rename list to blank name" do
    sign_in @alice

    patch task_list_path(@own_list), params: { task_list: { name: "" } }

    assert_redirected_to task_list_path(@own_list)
    assert_response :see_other
    assert_equal "O nome da lista não pode ficar em branco.", flash[:alert]
    assert_equal "Mercado", @own_list.reload.name
  end

  # Destroy

  test "destroys own list" do
    sign_in @alice

    assert_difference -> { TaskList.count }, -1 do
      delete task_list_path(@own_list)
    end

    assert_redirected_to home_path
    assert_response :see_other
  end

  test "cannot destroy another user's list" do
    sign_in @alice

    assert_no_difference -> { TaskList.count } do
      delete task_list_path(@other_list)
    end
  end

  # Reorder

  test "reorders own lists" do
    sign_in @alice
    work = task_lists(:alice_work)

    patch reorder_task_lists_path, params: { ids: [ work.id, @own_list.id ] }, as: :json

    assert_response :ok
    assert_equal 0, work.reload.position
    assert_equal 1, @own_list.reload.position
  end

  test "reorder without ids is a bad request" do
    sign_in @alice

    patch reorder_task_lists_path, as: :json

    assert_response :bad_request
  end

  test "reorder ignores another user's lists" do
    sign_in @alice

    patch reorder_task_lists_path, params: { ids: [ @own_list.id, @other_list.id ] }, as: :json

    assert_response :ok
    assert_equal 0, @other_list.reload.position
  end
end
