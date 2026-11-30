require "test_helper"

class DevicesControllerTest < ActionDispatch::IntegrationTest
  test "can log out all other devices" do
    other = users(:alice).sessions.create!(user_agent: "other browser", ip_address: "10.0.0.1")
    sign_in_as users(:alice)

    get devices_path
    assert_response :success

    delete others_devices_path
    assert_redirected_to devices_path
    assert_not Session.exists?(other.id)

    get devices_path # the current session survives
    assert_response :success
  end

  test "cannot touch another user's session" do
    bob_session = users(:bob).sessions.create!(user_agent: "bob", ip_address: "10.0.0.2")
    sign_in_as users(:alice)

    delete device_path(bob_session)
    assert_response :not_found
    assert Session.exists?(bob_session.id)
  end
end
