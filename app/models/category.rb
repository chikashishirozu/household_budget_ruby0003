class Category < ApplicationRecord
  belongs_to :user
  has_many :transactions, dependent: :destroy
  has_many :budget_goals, dependent: :destroy

  CATEGORY_TYPES = {
    'food' => '食費',
    'housing' => '住居費',
    'transportation' => '交通費',
    'entertainment' => '娯楽費',
    'emergency' => '緊急資金',
    'other' => 'その他'
  }.freeze

  PRIORITIES = {
    'high' => '高',
    'medium' => '中',
    'low' => '低'
  }.freeze

  INCOME_NAMES = %w[給与 副収入 その他収入].freeze

  validates :name, presence: true, length: { maximum: 50 },
                   uniqueness: { scope: :user_id }
  validates :category_type, presence: true
  validates :description, length: { maximum: 200 }
  validates :budget_amount, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :priority, inclusion: { in: PRIORITIES.keys }
  validates :color, presence: true

  scope :income_categories, -> { where(name: INCOME_NAMES) }
  scope :expense_categories, -> { where.not(name: INCOME_NAMES) }
  scope :active, -> { where(is_active: true) }
  scope :by_category_type, ->(type) { where(category_type: type) }
end
