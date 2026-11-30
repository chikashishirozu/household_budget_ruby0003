class AddMissingFieldsToCategories < ActiveRecord::Migration[8.0]
  def change
    add_column :categories, :description, :text unless column_exists?(:categories, :description)
    add_column :categories, :category_type, :string unless column_exists?(:categories, :category_type)
    add_column :categories, :priority, :string, default: 'medium' unless column_exists?(:categories, :priority)
    add_column :categories, :budget_amount, :decimal, precision: 10, scale: 2 unless column_exists?(:categories, :budget_amount)
    add_column :categories, :is_active, :boolean, default: true unless column_exists?(:categories, :is_active)

    add_index :categories, :category_type unless index_exists?(:categories, :category_type)
    add_index :categories, :is_active unless index_exists?(:categories, :is_active)
  end
end
