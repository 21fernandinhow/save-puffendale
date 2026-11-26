require "test_helper"

class InstallControllerTest < ActionDispatch::IntegrationTest
  test "install page is public" do
    get install_path
    assert_response :success
  end
end
