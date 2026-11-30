class AddEndDateToBudgetGoals < ActiveRecord::Migration[8.0]
  def change
    add_column :budget_goals, :end_date, :date unless column_exists?(:budget_goals, :end_date)
  end
end
