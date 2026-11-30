require "test_helper"

class BudgetGoalTest < ActiveSupport::TestCase
  test "current_spending sums this month's expenses of the category" do
    goal = budget_goals(:alice_food_goal)
    assert_equal 1_200, goal.current_spending
    assert_equal 8_800, goal.remaining_budget
    assert_equal 12.0, goal.usage_rate.to_f
  end

  test "one goal per category and month" do
    dup = users(:alice).budget_goals.new(category: categories(:alice_food), monthly_limit: 5_000,
                                         current_month: Date.current.month, current_year: Date.current.year)
    assert_not dup.valid?
  end
end
