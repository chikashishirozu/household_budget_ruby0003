class Transaction < ApplicationRecord
  belongs_to :user
  belongs_to :category

  validates :amount, presence: true, numericality: { greater_than: 0 }
  validates :description, presence: true
  validates :transaction_date, presence: true
  validates :transaction_type, presence: true, inclusion: { in: %w[income expense] }
  validate :category_must_belong_to_user

  scope :income, -> { where(transaction_type: 'income') }
  scope :expense, -> { where(transaction_type: 'expense') }
  scope :current_month, -> { where(transaction_date: Date.current.all_month) }
  scope :recent, -> { order(transaction_date: :desc, created_at: :desc) }

  # Filter by month. An invalid year/month yields an empty relation.
  scope :for_month, ->(year, month) {
    begin
      where(transaction_date: Date.new(year, month, 1).all_month)
    rescue ArgumentError, TypeError
      none
    end
  }

  # Call through an association (Current.user.transactions.monthly_summary(...))
  # so that the result stays scoped to that user.
  def self.monthly_summary(year, month)
    scoped = for_month(year, month)
    income = scoped.income.sum(:amount)
    expense = scoped.expense.sum(:amount)
    { income: income, expense: expense, balance: income - expense }
  end

  def income?
    transaction_type == 'income'
  end

  def formatted_amount
    transaction_type == 'income' ? amount : -amount
  end

  private

  # Prevents attaching a transaction to somebody else's category by
  # tampering with category_id.
  def category_must_belong_to_user
    return if category.nil? || user_id.nil?
    errors.add(:category, "が不正です") if category.user_id != user_id
  end
end
