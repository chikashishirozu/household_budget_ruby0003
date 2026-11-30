class CategoriesController < ApplicationController
  before_action :set_category, only: %i[show edit update destroy]

  # GET /categories
  def index
    @categories = Current.user.categories.order(:name)
    @categories = @categories.by_category_type(params[:category_type]) if params[:category_type].present?

    case params[:status]
    when 'active'   then @categories = @categories.where(is_active: true)
    when 'inactive' then @categories = @categories.where(is_active: false)
    end
  end

  # GET /categories/1
  def show
  end

  # GET /categories/new
  def new
    @category = Current.user.categories.new
  end

  # GET /categories/1/edit
  def edit
  end

  # POST /categories
  def create
    @category = Current.user.categories.new(category_params)

    if @category.save
      redirect_to @category, notice: 'カテゴリーが正常に作成されました。'
    else
      render :new, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /categories/1
  def update
    if @category.update(category_params)
      redirect_to @category, notice: 'カテゴリーが正常に更新されました。'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # DELETE /categories/1
  def destroy
    @category.destroy
    redirect_to categories_path, status: :see_other, notice: 'カテゴリーが正常に削除されました。'
  end

  private

  def set_category
    @category = Current.user.categories.find(params[:id])
  end

  def category_params
    params.require(:category).permit(:name, :description, :color, :category_type, :priority, :budget_amount, :is_active)
  end
end
