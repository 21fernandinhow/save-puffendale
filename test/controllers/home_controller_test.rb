require "test_helper"

class HomeControllerTest < ActionDispatch::IntegrationTest
  test "visitor sees landing page at root" do
    get root_path
    assert_response :success
    assert_select "h1", text: "Olá aventureiro(a)!"
  end

  test "visitor sees landing page at /home" do
    get home_path
    assert_response :success
    assert_select "h1", text: "Olá aventureiro(a)!"
  end

  test "signed in user sees dashboard with own lists" do
    sign_in users(:alice)

    get home_path

    assert_response :success
    assert_select "h1", text: "Bem-vindo, Alice!"
    assert_select ".card-title", text: "Mercado"
    assert_select ".card-title", text: "Trabalho"
    assert_select ".card-title", text: "Casa", count: 0
  end

  test "dashboard shows completion percentage" do
    sign_in users(:alice)

    get home_path

    # Mercado: 1 of 2 tasks done
    assert_select "p", text: "50% concluído"
  end
end
