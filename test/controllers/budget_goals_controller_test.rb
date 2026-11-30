require "test_helper"

class BudgetGoalsControllerTest < ActionDispatch::IntegrationTest
  setup { sign_in_as users(:alice) }

  test "index renders" do
    get budget_goals_path
    assert_response :success
  end

  test "create a goal for the next month" do
    next_month = Date.current.next_month
    assert_difference -> { users(:alice).budget_goals.count }, 1 do
      post budget_goals_path, params: { budget_goal: {
        category_id: categories(:alice_food).id, monthly_limit: 30_000,
        current_year: next_month.year, current_month: next_month.month, priority: "high"
      } }
    end
    assert_redirected_to budget_goals_path
  end

  test "cannot create a goal on someone else's category" do
    assert_no_difference -> { BudgetGoal.count } do
      post budget_goals_path, params: { budget_goal: {
        category_id: categories(:bob_food).id, monthly_limit: 1_000,
        current_year: 2030, current_month: 1
      } }
    end
    assert_response :unprocessable_entity
  end
end
