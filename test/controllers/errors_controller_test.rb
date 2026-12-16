require "test_helper"

class ErrorsControllerTest < ActionDispatch::IntegrationTest
  # "/404" and "/500" are served by public/*.html before reaching the router,
  # so hit the controller through its named routes.
  test "not found page returns 404" do
    get errors_not_found_path
    assert_response :not_found
  end

  test "internal server error page returns 500" do
    get errors_internal_server_error_path
    assert_response :internal_server_error
  end
end
