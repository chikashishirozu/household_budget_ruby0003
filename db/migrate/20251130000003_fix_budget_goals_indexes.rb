# budget_goals.year was NOT NULL + UNIQUE, which meant "one goal per year for
# the whole app" and made every save fail because the form never sent `year`.
# A goal is really "one category, one month".
class FixBudgetGoalsIndexes < ActiveRecord::Migration[8.0]
  def change
    remove_index :budget_goals, :year, if_exists: true
    change_column_null :budget_goals, :year, true
    add_index :budget_goals, [:category_id, :current_year, :current_month],
              unique: true, name: "idx_budget_goals_category_period"
  end
end
