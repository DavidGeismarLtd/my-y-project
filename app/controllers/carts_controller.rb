class CartsController < ApplicationController
  include DatalayerSupport
  include Cart
  helper_method :cart_items_for_gtm
  skip_before_action :authenticate_user!
  skip_before_action :verify_authenticity_token, only: :add

  def add
    if SessionHasAvailableSeatsService.call(
      learning_item_global_id: checkout_params[:learning_item_global_id]
    )
      unless cart_includes_product(checkout_params[:product_id])
        session["cart_#{current_tenant.id}"].push(
          checkout_params
        )
      end
      @items_count = cart.count
      flash[:success] = I18n.t(
        'views.cart.show.alert.added_successfully',
        item_name: product.yunoo_title
      )
    else
      session = GlobalID::Locator.locate checkout_params[:learning_item_global_id]
      flash[:error] = I18n.t(
        'checkout.errors.full_session',
        session_details: session.yunoo_title
      )
    end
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
      item_name: product.yunoo_title
    )
    redirect_to cart_path
  end

  def show
    @products = cart.map { |item| Product.find(item[:product_id]) }
  end

  private

  def product
    @product ||= Product.find(params[:product_id] || checkout_params[:product_id])
  end

  def checkout_params
    return [] unless params[:checkout].present?

    params[:checkout].permit(%i[product_id learning_item_global_id]).to_h.symbolize_keys
  end
end
