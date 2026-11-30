require "test_helper"

class RegistrationsControllerTest < ActionDispatch::IntegrationTest
  test "sign up creates a user and logs them in" do
    assert_difference -> { User.count }, 1 do
      post registration_path, params: { user: {
        email_address: "carol@example.com",
        password: "a-long-password-1",
        password_confirmation: "a-long-password-1"
      } }
    end
    assert_redirected_to root_path
    follow_redirect!
    assert_response :success
  end

  test "sign up with a short password re-renders the form (422)" do
    assert_no_difference -> { User.count } do
      post registration_path, params: { user: {
        email_address: "carol@example.com", password: "short", password_confirmation: "short"
      } }
    end
    assert_response :unprocessable_entity
  end
end
