require "test_helper"

class CategoryTest < ActiveSupport::TestCase
  test "same name is allowed for different users" do
    assert categories(:alice_food).valid?
    assert categories(:bob_food).valid?
  end

  test "name must be unique within a user" do
    dup = users(:alice).categories.new(name: "食費", category_type: "food", color: "#000000")
    assert_not dup.valid?
  end
end
