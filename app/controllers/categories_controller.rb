class CategoriesController < ApplicationController
  skip_before_action :verify_authenticity_token

  def update
    category = Category.find(params[:id])
    category.update(category_params)
  end

  private

  def category_params
    params.require(:category).permit(:description, :long_description, :home_description)
  end
end
