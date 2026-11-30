class AddPriorityToBudgetGoal < ActiveRecord::Migration[8.0]
  def change
    add_column :budget_goals, :priority, :string, default: 'medium' unless column_exists?(:budget_goals, :priority)
  end
end
