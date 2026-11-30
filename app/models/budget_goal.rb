class BudgetGoal < ApplicationRecord
  belongs_to :user
  belongs_to :category

  validates :monthly_limit, presence: true, numericality: { greater_than: 0 }
  validates :current_month, presence: true, inclusion: { in: 1..12 }
  validates :current_year, presence: true,
                           numericality: { only_integer: true, greater_than: 2000, less_than: 3000 }
  validates :category_id, uniqueness: { scope: %i[current_year current_month],
                                        message: "は、この年月にすでに予算が設定されています" }
  validate :category_must_belong_to_user

  def period
    Date.new(current_year, current_month, 1)
  end

  def current_spending
    category.transactions.expense.where(transaction_date: period.all_month).sum(:amount)
  end

  def remaining_budget
    monthly_limit - current_spending
  end

  # Percentage of the budget already used (can exceed 100).
  def usage_rate
    return 0 if monthly_limit.to_d.zero?
    (current_spending / monthly_limit * 100).round(1)
  end

  # Percentage of the budget still remaining.
  def achievement_rate
    return 0 if monthly_limit.to_d.zero?
    ((monthly_limit - current_spending) / monthly_limit * 100).round(2)
  end

  private

  def category_must_belong_to_user
    return if category.nil? || user_id.nil?
    errors.add(:category, "が不正です") if category.user_id != user_id
  end
end
