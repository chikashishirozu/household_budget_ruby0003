class BudgetGoalsController < ApplicationController
  before_action :set_budget_goal, only: %i[edit update destroy]
  before_action :set_categories, only: %i[new create edit update]

  def index
    @budget_goals = Current.user.budget_goals.includes(:category)
                           .order(current_year: :desc, current_month: :desc)
  end

  def new
    @budget_goal = Current.user.budget_goals.new(
      current_year: Date.current.year,
      current_month: Date.current.month
    )
  end

  def create
    @budget_goal = Current.user.budget_goals.new(budget_goal_params)

    if @budget_goal.save
      redirect_to budget_goals_path, notice: '予算を登録しました。'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @budget_goal.update(budget_goal_params)
      redirect_to budget_goals_path, notice: '予算を更新しました。'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @budget_goal.destroy
    redirect_to budget_goals_path, status: :see_other, notice: '予算を削除しました。'
  end

  private

  def set_budget_goal
    @budget_goal = Current.user.budget_goals.find(params[:id])
  end

  def set_categories
    @categories = Current.user.categories.order(:name)
  end

  def budget_goal_params
    params.require(:budget_goal).permit(:category_id, :monthly_limit, :current_month,
                                        :current_year, :priority)
  end
end
