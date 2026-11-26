require "test_helper"

class AuthenticationTest < ActionDispatch::IntegrationTest
  test "sign up with name" do
    assert_difference -> { User.count }, 1 do
      post user_registration_path, params: {
        user: {
          name: "Carol",
          email: "carol@example.com",
          password: FIXTURE_PASSWORD,
          password_confirmation: FIXTURE_PASSWORD
        }
      }
    end

    user = User.find_by(email: "carol@example.com")
    assert_equal "Carol", user.name
    assert_equal "normal", user.difficulty
    assert_equal 0, user.magic_points
  end

  test "sign up without name fails" do
    assert_no_difference -> { User.count } do
      post user_registration_path, params: {
        user: { email: "carol@example.com", password: FIXTURE_PASSWORD, password_confirmation: FIXTURE_PASSWORD }
      }
    end
  end

  test "login redirects to home" do
    post user_session_path, params: { user: { email: "alice@example.com", password: FIXTURE_PASSWORD } }
    assert_redirected_to home_path
  end

  test "login with wrong password fails" do
    post user_session_path, params: { user: { email: "alice@example.com", password: "errada" } }
    assert_response :unprocessable_entity
  end

  test "logout redirects to login page" do
    sign_in users(:alice)
    delete destroy_user_session_path
    assert_redirected_to new_user_session_path
  end
end
