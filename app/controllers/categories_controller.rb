class CategoriesController < ApplicationController
  skip_before_action :authenticate_user!
  include CatalogScoped
  include CatalogAccessVerification

  def index
    @categories = Category.in_published_products.in_catalog(@catalog)
  end

  def show; end
end
