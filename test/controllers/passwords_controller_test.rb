require "test_helper"

class PasswordsControllerTest < ActionDispatch::IntegrationTest
  test "reset request answers the same for unknown addresses" do
    post passwords_path, params: { email_address: "nobody@example.com" }
    assert_redirected_to new_session_path
  end

  test "reset request sends a mail for a known address" do
    assert_enqueued_emails 1 do
      post passwords_path, params: { email_address: users(:alice).email_address }
    end
  end

  test "valid token resets the password and logs out every device" do
    user = users(:alice)
    user.sessions.create!(user_agent: "x", ip_address: "10.0.0.3")

    put password_path(user.password_reset_token),
        params: { password: "brand-new-password", password_confirmation: "brand-new-password" }

    assert_redirected_to new_session_path
    assert_equal 0, user.sessions.count
    assert User.authenticate_by(email_address: user.email_address, password: "brand-new-password")
  end

  test "invalid token is rejected" do
    get edit_password_path("bogus-token")
    assert_redirected_to new_password_path
  end
end
