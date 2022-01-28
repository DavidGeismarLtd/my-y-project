class PaymentLinksController < ApplicationController
  skip_before_action :authenticate_user!, raise: false
  before_action :set_payment_link
  def checkout
    cart = build_cart
    @stripe_session = StripeSessionsCreator.new(
      user: current_or_guest_user,
      account: ActsAsTenant.current_tenant,
      cart: cart,
      shop: current_shop,
      checkout_type: :cart
    ).perform
    render 'checkouts/checkout', layout: 'payment_links_layout'
  end

  protected

  def build_cart
    cart = []
    @payment_link.products.each do |product|
      cart.push({
                  product_id: product.id,
                  session_id: product.associated_session.id
                })
    end
    cart
  end

  def product_associated_session(product)
    session = product.associated_session

    raise NoSessionErrror if session.nil?
  rescue NoSessionErrror
    flash[:error] = 'This is not a valid payment link, please contact the administrator'
    redirect_to cancel_url
  end

  def set_payment_link
    @payment_link = PaymentLink.find(params[:id])
  end
end
