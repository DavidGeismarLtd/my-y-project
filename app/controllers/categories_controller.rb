class CategoriesController < ApplicationController
  skip_before_action :verify_authenticity_token
  # protect_from_forgery with: :null_session, if: Proc.new { |c| c.request.format == 'application/json' }

  def update
    category = Category.find(params[:id])
    category.update(category_params)
  end

  private

  def category_params
    params.require(:category).permit(:description)
  end
end
