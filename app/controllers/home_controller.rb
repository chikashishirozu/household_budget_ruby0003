class HomeController < ApplicationController
  def top
    transactions = Current.user.transactions

    @current_month_income = transactions.income.current_month.sum(:amount)
    @current_month_expense = transactions.expense.current_month.sum(:amount)
    @current_month_balance = @current_month_income - @current_month_expense

    # 今月の予算の残り率
    current_budget_goals = Current.user.budget_goals.where(
      current_month: Date.current.month,
      current_year: Date.current.year
    )

    if current_budget_goals.exists?
      total_budget = current_budget_goals.sum(:monthly_limit)
      total_spent = current_budget_goals.sum(&:current_spending)
      @achievement_rate = total_budget > 0 ? ((total_budget - total_spent) / total_budget * 100).round(2) : 0
    else
      @achievement_rate = 0
    end

    # 最近の取引（上位7件）
    @recent_transactions = transactions.includes(:category).recent.limit(7).map do |transaction|
      {
        type: transaction.category.name,
        description: transaction.description,
        amount: transaction.formatted_amount,
        date: transaction.transaction_date.strftime('%m/%d'),
        category: transaction.transaction_type
      }
    end

    # 月別推移データ（過去6ヶ月）
    @monthly_data = (0..5).map do |i|
      month = Date.current.beginning_of_month - i.months
      summary = transactions.monthly_summary(month.year, month.month)
      { month: month.strftime('%Y年%m月') }.merge(summary)
    end.reverse
  end
end
