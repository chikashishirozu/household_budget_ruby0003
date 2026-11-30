require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "email is normalized" do
    user = User.new(email_address: "  Carol@Example.COM ", password: "long-enough-pass", password_confirmation: "long-enough-pass")
    assert user.valid?
    assert_equal "carol@example.com", user.email_address
  end

  test "password must be at least 12 characters" do
    user = User.new(email_address: "short@example.com", password: "short", password_confirmation: "short")
    assert_not user.valid?
    assert user.errors[:password].any?
  end

  test "email must be unique" do
    user = User.new(email_address: users(:alice).email_address, password: "long-enough-pass", password_confirmation: "long-enough-pass")
    assert_not user.valid?
    assert user.errors[:email_address].any?
  end

  test "authenticate_by accepts the right password only" do
    assert_equal users(:alice), User.authenticate_by(email_address: "alice@example.com", password: "password1234")
    assert_nil User.authenticate_by(email_address: "alice@example.com", password: "wrong-password")
  end
end
