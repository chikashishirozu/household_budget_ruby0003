class TransactionsController < ApplicationController
  before_action :set_transaction, only: %i[show edit update destroy]
  before_action :set_categories, only: %i[index new create edit update]

  def index
    scope = Current.user.transactions.includes(:category).recent

    scope = scope.where(category_id: params[:category_id]) if params[:category_id].present?
    scope = scope.where(transaction_type: params[:transaction_type]) if params[:transaction_type].present?

    start_date = parse_date(params[:start_date])
    end_date = parse_date(params[:end_date])
    scope = scope.where(transaction_date: start_date..end_date) if start_date && end_date

    # 合計は「絞り込んだ全件」で計算し、そのあとでページ分割する
    @total_income = scope.income.sum(:amount)
    @total_expense = scope.expense.sum(:amount)
    @transactions = scope.page(params[:page]).per(20)
  end

  def show
  end

  def new
    @transaction = Current.user.transactions.new(transaction_date: Date.current)
  end

  def create
    @transaction = Current.user.transactions.new(transaction_params)

    if @transaction.save
      redirect_to transactions_path, notice: '取引が正常に作成されました。'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @transaction.update(transaction_params)
      redirect_to transaction_path(@transaction), notice: '取引が正常に更新されました。'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @transaction.destroy
    redirect_to transactions_path, status: :see_other, notice: '取引が削除されました。'
  end

  private

  # 他人の取引は find で RecordNotFound (= 404) になる
  def set_transaction
    @transaction = Current.user.transactions.find(params[:id])
  end

  def set_categories
    @categories = Current.user.categories.order(:name)
  end

  def parse_date(value)
    Date.parse(value) if value.present?
  rescue Date::Error
    nil
  end

  def transaction_params
    params.require(:transaction).permit(:amount, :category_id, :description, :transaction_date, :transaction_type, :payment_method)
  end
end
