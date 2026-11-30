require "test_helper"

class CategoriesControllerTest < ActionDispatch::IntegrationTest
  setup { sign_in_as users(:alice) }

  test "index only lists my categories" do
    get categories_path
    assert_response :success
    assert_select ".category-card", count: 2
  end

  test "someone else's category is a 404" do
    get category_path(categories(:bob_food))
    assert_response :not_found
  end

  test "failed update re-renders with 422 instead of raising" do
    patch category_path(categories(:alice_food)), params: { category: { name: "" } }
    assert_response :unprocessable_entity
  end
end
