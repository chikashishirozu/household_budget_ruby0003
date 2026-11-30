# Step 2: make user_id mandatory once no orphaned rows remain.
class RequireUserOnOwnedTables < ActiveRecord::Migration[8.0]
  TABLES = %i[categories transactions budget_goals].freeze

  def up
    orphans = TABLES.to_h { |t| [t, select_value("SELECT COUNT(*) FROM #{t} WHERE user_id IS NULL").to_i] }
    if orphans.values.any?(&:positive?)
      raise <<~MSG
        Rows without an owner exist: #{orphans.inspect}
        Create your user first (sign up in the app, or `bin/rails runner 'User.create!(...)'`), then run:
          bin/rails budget:claim_orphans EMAIL=you@example.com
        and re-run `bin/rails db:migrate`.
        (For a throw-away development database you can simply run `bin/rails db:reset`.)
      MSG
    end

    TABLES.each { |t| change_column_null t, :user_id, false }
    add_index :categories, [:user_id, :name], unique: true
  end

  def down
    remove_index :categories, [:user_id, :name]
    TABLES.each { |t| change_column_null t, :user_id, true }
  end
end
