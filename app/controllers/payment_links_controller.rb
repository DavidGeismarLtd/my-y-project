class PaymentLinksController < ApplicationController
  skip_before_action :authenticate_user!, raise: false
  before_action :set_payment_link
  def checkout
    authorize(@payment_link)
    cart = build_cart
    @stripe_session = StripeSessionsCreator.new(
      user: current_or_guest_user,
      account: ActsAsTenant.current_tenant,
      cart: cart,
      shop: current_shop,
      checkout_type: :cart,
      cancel_url: @payment_link.cancel_url,
      success_url: @payment_link.success_url
    ).perform
    redirect_to(@stripe_session.url, allow_other_host: true) and return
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
  end

  def set_payment_link
    @payment_link = PaymentLink.find(params[:id])
  end
end
