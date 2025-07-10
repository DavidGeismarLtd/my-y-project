class LanguagesController < ApplicationController
  skip_before_action :authenticate_user!
  def index
    redirect_to products_path
  end

  def show
    redirect_to language_products_path(params[:id])
  end
end
