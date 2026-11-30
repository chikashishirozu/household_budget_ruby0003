class CreateBudgetGoals < ActiveRecord::Migration[8.0]
  def change
    create_table :budget_goals do |t|
      t.references :category, null: false, foreign_key: true
      t.string :priority, default: 'medium'      
      t.decimal :monthly_limit
      t.integer :current_month
      t.integer :current_year
      t.integer :year, null: false
      t.decimal :annual_savings_target, precision: 10, scale: 2
      t.decimal :monthly_budget_limit, precision: 10, scale: 2
      t.decimal :current_amount, precision: 10, scale: 2
      t.timestamps
    end
    
    add_index :budget_goals, :year, unique: true    
  end
end
