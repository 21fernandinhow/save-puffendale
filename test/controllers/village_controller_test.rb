require "test_helper"

class VillageControllerTest < ActionDispatch::IntegrationTest
  test "requires login" do
    get village_path
    assert_redirected_to new_user_session_path
  end

  test "devastated village with few points" do
    sign_in users(:alice) # 0 points

    get village_path

    assert_response :success
    assert_select "p", text: "Devastado"
    assert_select ".alert", count: 0
  end

  test "recovering village shows unlocked achievements" do
    sign_in users(:bob) # 100 points

    get village_path

    assert_response :success
    assert_select "p", text: "Se recuperando"
    assert_select ".alert", count: 8
    assert_select ".alert", text: /Os passáros voltaram a cantar!/
  end

  test "healthy village with many points" do
    users(:bob).update!(magic_points: 400)
    sign_in users(:bob)

    get village_path

    assert_select "p", text: "Saudável"
    assert_select ".alert", count: User::ACHIEVEMENTS.size
  end
end
