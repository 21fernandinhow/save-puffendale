require "test_helper"

class GameModesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:alice)
  end

  test "requires login" do
    get game_mode_path
    assert_redirected_to new_user_session_path
  end

  test "update requires login" do
    patch game_mode_path, params: { user: { difficulty: "hard" } }
    assert_redirected_to new_user_session_path
  end

  test "shows current game mode" do
    sign_in @user

    get game_mode_path

    assert_response :success
    assert_select "span", text: /Modo de jogo atual: Normal/
  end

  test "changes difficulty" do
    sign_in @user

    patch game_mode_path, params: { user: { difficulty: "hard" } }

    assert_redirected_to game_mode_path
    assert_equal "Modo de jogo definido.", flash[:notice]
    assert_equal "hard", @user.reload.difficulty
  end

  test "rejects unknown difficulty" do
    sign_in @user

    patch game_mode_path, params: { user: { difficulty: "impossivel" } }

    assert_response :unprocessable_entity
    assert_select ".alert-error", text: "Modo de jogo inválido."
    assert_select "span", text: /Modo de jogo atual: Normal/
    assert_equal "normal", @user.reload.difficulty
  end

  test "ignores params other than difficulty" do
    sign_in @user

    patch game_mode_path, params: { user: { difficulty: "easy", magic_points: 9999 } }

    assert_equal 0, @user.reload.magic_points
  end
end
