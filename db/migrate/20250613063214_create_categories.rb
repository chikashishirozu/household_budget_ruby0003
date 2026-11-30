class CreateCategories < ActiveRecord::Migration[7.1]
  def change
    create_table :categories do |t|
      t.string :name, null: false
      t.text :description
      t.string :category_type, null: false # 'income' or 'expense'
      t.string :priority, default: 'medium'
      t.string :color, default: '#3B82F6'
      t.decimal :budget_amount, precision: 10, scale: 2    
      t.boolean :is_active, default: true
      t.timestamps
    end
    
    add_index :categories, [:category_type, :is_active]
  end
end
