# Step 1 of multi-user support: add a nullable user_id.
# Existing rows are claimed by a user in the next step (see README_CHANGES.md,
# `bin/rails budget:claim_orphans`).
class AddUserToOwnedTables < ActiveRecord::Migration[8.0]
  def change
    %i[categories transactions budget_goals].each do |table|
      add_reference table, :user, null: true, foreign_key: true
    end
  end
end
