class AddPriorityToCategories < ActiveRecord::Migration[8.0]
  def change
    add_column :categories, :priority, :string, default: 'medium'
  end
end
