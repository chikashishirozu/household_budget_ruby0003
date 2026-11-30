# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.0].define(version: 2025_11_30_000005) do
  create_table "budget_goals", force: :cascade do |t|
    t.integer "category_id", null: false
    t.decimal "monthly_limit"
    t.integer "current_month"
    t.integer "current_year"
    t.integer "year"
    t.decimal "annual_savings_target", precision: 10, scale: 2
    t.decimal "monthly_budget_limit", precision: 10, scale: 2
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "priority", default: "medium"
    t.decimal "current_amount", precision: 10, scale: 2, default: "0.0", null: false
    t.date "start_date"
    t.date "end_date"
    t.integer "user_id", null: false
    t.index ["category_id", "current_year", "current_month"], name: "idx_budget_goals_category_period", unique: true
    t.index ["category_id"], name: "index_budget_goals_on_category_id"
    t.index ["user_id"], name: "index_budget_goals_on_user_id"
  end

  create_table "categories", force: :cascade do |t|
    t.string "name", null: false
    t.string "category_type", null: false
    t.string "color", default: "#3B82F6"
    t.boolean "active", default: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "priority", default: "medium"
    t.decimal "budget_amount", precision: 10, scale: 2
    t.boolean "is_active", default: true
    t.text "description"
    t.integer "user_id", null: false
    t.index ["category_type", "active"], name: "index_categories_on_category_type_and_active"
    t.index ["category_type"], name: "index_categories_on_category_type"
    t.index ["is_active"], name: "index_categories_on_is_active"
    t.index ["user_id", "name"], name: "index_categories_on_user_id_and_name", unique: true
    t.index ["user_id"], name: "index_categories_on_user_id"
  end

  create_table "sessions", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "ip_address"
    t.string "user_agent"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "transactions", force: :cascade do |t|
    t.date "transaction_date", null: false
    t.decimal "amount", precision: 10, scale: 2, null: false
    t.string "transaction_type", null: false
    t.integer "category_id", null: false
    t.text "description"
    t.string "payment_method"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["category_id", "transaction_date"], name: "index_transactions_on_category_id_and_transaction_date"
    t.index ["category_id"], name: "index_transactions_on_category_id"
    t.index ["transaction_date"], name: "index_transactions_on_transaction_date"
    t.index ["transaction_type", "transaction_date"], name: "index_transactions_on_transaction_type_and_transaction_date"
    t.index ["user_id"], name: "index_transactions_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email_address", null: false
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
  end

  add_foreign_key "budget_goals", "categories"
  add_foreign_key "budget_goals", "users"
  add_foreign_key "categories", "users"
  add_foreign_key "sessions", "users"
  add_foreign_key "transactions", "categories"
  add_foreign_key "transactions", "users"
end
