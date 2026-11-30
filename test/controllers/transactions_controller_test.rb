require "test_helper"

class TransactionsControllerTest < ActionDispatch::IntegrationTest
  setup { sign_in_as users(:alice) }

  test "index shows only my transactions" do
    get transactions_path
    assert_response :success
    assert_includes response.body, "ランチ"
    assert_not_includes response.body, "ボブのランチ"
  end

  test "someone else's transaction is a 404" do
    get transaction_path(transactions(:bob_lunch))
    assert_response :not_found
  end

  test "someone else's transaction cannot be deleted" do
    assert_no_difference -> { Transaction.count } do
      delete transaction_path(transactions(:bob_lunch))
    end
    assert_response :not_found
  end

  test "create attaches the transaction to me" do
    assert_difference -> { users(:alice).transactions.count }, 1 do
      post transactions_path, params: { transaction: {
        category_id: categories(:alice_food).id, amount: 800, transaction_type: "expense",
        description: "コーヒー", transaction_date: Date.current
      } }
    end
    assert_redirected_to transactions_path
  end

  test "create with someone else's category is rejected" do
    assert_no_difference -> { Transaction.count } do
      post transactions_path, params: { transaction: {
        category_id: categories(:bob_food).id, amount: 800, transaction_type: "expense",
        description: "不正", transaction_date: Date.current
      } }
    end
    assert_response :unprocessable_entity
  end

  test "destroy my own transaction" do
    assert_difference -> { Transaction.count }, -1 do
      delete transaction_path(transactions(:alice_lunch))
    end
    assert_redirected_to transactions_path
  end
end
