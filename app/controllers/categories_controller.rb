class CategoriesController < ApplicationController
  skip_before_action :authenticate_user!
  def index
    @categories = Category.in_published_products
  end

  def show; end
end
