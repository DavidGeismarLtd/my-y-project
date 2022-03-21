class CartsController < ApplicationController
  # include DatalayerSupport
  include Cart
  helper_method :cart_items_for_gtm
  before_action :set_product, only: %i[add remove]
  skip_before_action :authenticate_user!
  skip_before_action :verify_authenticity_token, only: :add

  def add
    unless cart_includes_product(checkout_params[:product_id])
      session["cart_#{current_tenant.id}"].push(
        product_id: checkout_params[:product_id],
        session_id: checkout_params[:session_id]
      )
    end
    @items_count = cart.count
    flash[:success] = I18n.t(
      'views.cart.show.alert.added_successfully',
      item_name: @product.item.yunoo_title
    )
    redirect_back(fallback_location: root_path)
  end

  def remove
    cart ||= []
    session["cart_#{current_tenant.id}"].delete_if do |item|
      item['product_id'] == params[:product_id]
    end
    @items_count = cart.count
    flash[:success] = I18n.t(
      'views.cart.show.alert.removed_successfully',
      item_name: @product.item.yunoo_title
    )
    redirect_to cart_path
  end

  def show
    @products_sessions = cart.map do |item|
      {
        product: Product.find(item[:product_id]),
        session: Session.find(item[:session_id])
      }
    end
    # add item categories later
  end

  private

  def set_product
    @product = Product.find(params[:product_id] || checkout_params[:product_id])
  end

  def checkout_params
    return [] unless params[:checkout].present?

    if params[:checkout]['product_id'].starts_with?('product')
      session_id = params[:checkout]['product_id'].split('-').last
      product_id = params[:checkout]['product_id'].split('-')[1]
      # TODO: change how this works :( should be completely rethought to handle default program price
      params[:checkout]['product_id'] = product_id
      params[:checkout]['session_id'] = session_id
    end
    params[:checkout].permit(%i[product_id session_id]).to_h.symbolize_keys
  end
end
