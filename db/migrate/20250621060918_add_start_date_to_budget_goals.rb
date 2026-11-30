class AddStartDateToBudgetGoals < ActiveRecord::Migration[8.0]
  def change
    add_column :budget_goals, :start_date, :date unless column_exists?(:budget_goals, :start_date)
  end
end
