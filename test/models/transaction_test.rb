require "test_helper"

class TransactionTest < ActiveSupport::TestCase
  test "amount must be positive" do
    tx = users(:alice).transactions.new(category: categories(:alice_food), amount: -5,
                                        transaction_type: "expense", description: "x",
                                        transaction_date: Date.current)
    assert_not tx.valid?
    assert tx.errors[:amount].any?
  end

  test "cannot use another user's category" do
    tx = users(:alice).transactions.new(category: categories(:bob_food), amount: 100,
                                        transaction_type: "expense", description: "x",
                                        transaction_date: Date.current)
    assert_not tx.valid?
    assert tx.errors[:category].any?
  end

  test "monthly_summary is scoped to the association it is called on" do
    summary = users(:alice).transactions.monthly_summary(Date.current.year, Date.current.month)
    assert_equal 250_000, summary[:income]
    assert_equal 1_200, summary[:expense]
    assert_equal 248_800, summary[:balance]
  end

  test "invalid month yields an empty summary instead of raising" do
    summary = users(:alice).transactions.monthly_summary(2026, 13)
    assert_equal 0, summary[:income]
  end
end
