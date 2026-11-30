require "test_helper"

class ReportsControllerTest < ActionDispatch::IntegrationTest
  setup { sign_in_as users(:alice) }

  test "monthly report renders" do
    get reports_monthly_path
    assert_response :success
  end

  test "monthly report survives a bogus month" do
    get reports_monthly_path(year: 2026, month: 13)
    assert_response :success
  end

  test "annual report renders" do
    get reports_annual_path
    assert_response :success
  end
end
