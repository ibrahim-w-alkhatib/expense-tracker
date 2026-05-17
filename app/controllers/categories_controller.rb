class CategoriesController < ApplicationController
  before_action :authenticate_user!

  def index
    categories = current_user.categories.map do |category|
      {
        id: category.id,
        name: category.name,
        color: category.color
      }
    end

    render inertia: "Categories/Index", props: {
      categories: categories
    }
  end

  def create
    category = current_user.categories.build(category_params)

    if category.save
      redirect_to categories_path, notice: "Category created!"
    else
      redirect_to categories_path, alert: category.errors.full_messages.join(", ")
    end
  end

  def update
    category = current_user.categories.find(params[:id])
    if category.update(category_params)
      redirect_to categories_path, notice: "Category updated!"
    else
      redirect_to categories_path, alert: category.errors.full_messages.join(", ")
    end
  end

  def destroy
    category = current_user.categories.find(params[:id])
    if category.destroy
      redirect_to categories_path, notice: "Category deleted!"
    else
      redirect_to categories_path, alert: category.errors.full_messages.join(", ")
    end
  end

  private

  def category_params
    params.require(:category).permit(:name, :color)
  end
end
