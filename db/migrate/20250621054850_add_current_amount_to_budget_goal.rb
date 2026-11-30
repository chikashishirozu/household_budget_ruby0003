class AddCurrentAmountToBudgetGoal < ActiveRecord::Migration[8.0]
  def change
    return if column_exists?(:budget_goals, :current_amount)

    add_column :budget_goals, :current_amount, :decimal,
      precision: 10,
      scale: 2,
      default: 0.0,
      null: false
  end
end
