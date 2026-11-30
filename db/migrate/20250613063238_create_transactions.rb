# db/migrate/003_create_transactions.rb
class CreateTransactions < ActiveRecord::Migration[7.1]
  def change
    create_table :transactions do |t|
      t.date :transaction_date, null: false
      t.decimal :amount, precision: 10, scale: 2, null: false
      t.string :transaction_type, null: false # 'income' or 'expense'
      t.references :category, null: false, foreign_key: true
      t.text :description
      t.string :payment_method # 'cash', 'credit_card', 'bank_transfer'
      t.timestamps
    end
    
    # パフォーマンス重視のインデックス設計
    add_index :transactions, :transaction_date
    add_index :transactions, [:transaction_type, :transaction_date]
    add_index :transactions, [:category_id, :transaction_date]
  end
end
