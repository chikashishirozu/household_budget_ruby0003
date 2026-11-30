# db/seeds.rb
# 開発用のデモユーザーとサンプルデータを作成します(本番環境では何もしません)。
#   メールアドレス: demo@example.com / パスワード: demo-password-123
return unless Rails.env.development?

user = User.find_or_create_by!(email_address: "demo@example.com") do |u|
  u.password = "demo-password-123"
  u.password_confirmation = "demo-password-123"
end

categories = {
  "給与"       => { category_type: "other",          color: "#10B981" },
  "副収入"     => { category_type: "other",          color: "#059669" },
  "食費"       => { category_type: "food",           color: "#EF4444" },
  "交通費"     => { category_type: "transportation", color: "#F97316" },
  "光熱費"     => { category_type: "housing",        color: "#EAB308" },
  "娯楽"       => { category_type: "entertainment",  color: "#8B5CF6" },
  "その他"     => { category_type: "other",          color: "#6B7280" }
}.to_h do |name, attrs|
  [name, user.categories.find_or_create_by!(name: name) { |c| c.assign_attributes(attrs) }]
end

month_start = Date.current.beginning_of_month

if user.transactions.none?
  user.transactions.create!(category: categories["給与"], transaction_type: "income",
                            transaction_date: month_start, amount: 250_000,
                            description: "月給", payment_method: "bank_transfer")

  user.transactions.create!(category: categories["交通費"], transaction_type: "expense",
                            transaction_date: month_start, amount: 15_000,
                            description: "定期券", payment_method: "credit_card")

  5.times do |i|
    user.transactions.create!(category: categories["食費"], transaction_type: "expense",
                              transaction_date: [month_start + (i * 5).days, Date.current].min,
                              amount: rand(2_000..8_000),
                              description: "食材購入 #{i + 1}", payment_method: "credit_card")
  end
end

user.budget_goals.find_or_create_by!(category: categories["食費"],
                                     current_year: month_start.year,
                                     current_month: month_start.month) do |g|
  g.monthly_limit = 40_000
end

puts "Seed data created. Login: demo@example.com / demo-password-123"
puts "Users: #{User.count}, Categories: #{Category.count}, Transactions: #{Transaction.count}, Budget goals: #{BudgetGoal.count}"
