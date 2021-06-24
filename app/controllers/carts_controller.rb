class CartsController < ApplicationController
  include Cart
  skip_before_action :authenticate_user!

  def add
    unless cart_includes_product(params[:product_id])
      session[:cart].push(
        product_id: params[:product_id],
        session_id: params[:session_id]
      )
    end
    @items_count = cart.count
    respond_to do |format|
      format.html { redirect_back(fallback_location: '/') }
    end
  end

  def remove
    cart ||= []
    session[:cart].delete_if do |item|
      item['product_id'] == params[:product_id]
    end
    @items_count = cart.count
    respond_to do |format|
      format.html { redirect_back fallback_location: '/' }
    end
  end

  def show
    @products_sessions = cart.map do |item|
      {
        product: Product.find(item[:product_id]),
        session: Session.find(item[:session_id])
      }
    end
  end
end
