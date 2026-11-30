class ReportsController < ApplicationController
  def monthly
    year  = params[:year].presence&.to_i || Date.current.year
    month = (params[:month].presence&.to_i || Date.current.month).clamp(1, 12)
    year  = Date.current.year unless year.between?(2000, 2999)
    @year, @month = year, month
    @date = Date.new(year, month, 1)

    all = Current.user.transactions
    @transactions = all.for_month(year, month).includes(:category)
    @summary = all.monthly_summary(year, month)

    @expense_by_category = @transactions.expense.joins(:category)
                                        .group('categories.name').sum(:amount)
                                        .sort_by { |_, amount| -amount }
    @income_by_category = @transactions.income.joins(:category)
                                       .group('categories.name').sum(:amount)
                                       .sort_by { |_, amount| -amount }

    @daily_trend = @transactions.group(:transaction_date)
                                .group(:transaction_type)
                                .sum(:amount)
  end

  def annual
    year = params[:year].presence&.to_i || Date.current.year
    @year = year.between?(2000, 2999) ? year : Date.current.year

    all = Current.user.transactions
    @monthly_summaries = (1..12).map do |month|
      all.monthly_summary(@year, month).merge(month: month, month_name: "#{month}月")
    end
    @total_income  = @monthly_summaries.sum { |s| s[:income] }
    @total_expense = @monthly_summaries.sum { |s| s[:expense] }
    @total_savings = @total_income - @total_expense
  end
end
