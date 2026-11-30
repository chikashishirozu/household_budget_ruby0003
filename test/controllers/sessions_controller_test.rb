require "test_helper"

class SessionsControllerTest < ActionDispatch::IntegrationTest
  test "protected pages redirect to login" do
    get transactions_path
    assert_redirected_to new_session_path
  end

  test "login with valid credentials" do
    assert_difference -> { Session.count }, 1 do
      sign_in_as users(:alice)
    end
    assert_redirected_to root_path
    follow_redirect!
    assert_response :success
  end

  test "login with a wrong password is rejected" do
    assert_no_difference -> { Session.count } do
      sign_in_as users(:alice), password: "nope-nope-nope"
    end
    assert_redirected_to new_session_path
  end

  test "login returns the user to the page they originally wanted" do
    get transactions_path
    sign_in_as users(:alice)
    assert_redirected_to transactions_url
  end

  test "logout destroys the session" do
    sign_in_as users(:alice)
    assert_difference -> { Session.count }, -1 do
      delete session_path
    end
    assert_redirected_to new_session_path
    get transactions_path
    assert_redirected_to new_session_path
  end

  test "a session idle for more than 30 days is treated as logged out" do
    sign_in_as users(:alice)
    Session.update_all(updated_at: 31.days.ago)
    get transactions_path
    assert_redirected_to new_session_path
  end
end
