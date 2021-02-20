class FunnelsController < ApplicationController
  before_action :set_cart, only: [:checkout]
  before_action :set_checkout, only: [:checkout]
  include Cart

  def checkout
    respond_to do |format|
      format.js { render :checkout, locals: { stripe_session: stripe_session } }
      format.html { render :redirect_to_checkout, locals: { stripe_session: stripe_session } }
    end
  end

  private

  def set_cart
    self.cart = add_to_cart_params unless add_to_cart_params.empty?
  end

  # TODO: remove if unused
  def set_checkout
    @checkout = Checkout.new(
      cart: cart
    )
  end

  def add_to_cart_params
    return [] unless params[:add_to_cart].present?

    [params[:add_to_cart].permit([:product_id]).to_h.symbolize_keys]
  end

  def cart_items
    @cart_items = cart.map do |item|
      Product.find(item[:product_id])
    end
  end

  def stripe_session
    # find_or_create_stripe_customer
    StripeSessionsCreator.new(
      line_items:
        cart_items.map do |cart_item|
          image_cover_url = cart_item.item.image_cover.attached? ? url_for(cart_item.item.image_cover) : nil
          {
            product_name: cart_item.item.title,
            product_image_url: image_cover_url,
            amount: cart_item.price_in_cents,
            quantity: 1
          }
        end,
      host: ENV.fetch('STRIPE_DOMAIN'),
      metadata: {
        product_ids: cart_items.pluck(:id).join(', ')
      }
    ).perform
  end

  def find_or_create_stripe_customer
    StripeFindOrCreateCustomer.perform(current_user)
  end
end
