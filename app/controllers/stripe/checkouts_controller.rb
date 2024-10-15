module Stripe
  class CheckoutsController < ApplicationController
    skip_before_action :authenticate_user!
    helper_method :stripe_payment_mode

    def embedded_checkout; end

    def create_checkout_session
      stripe_session = Stripe::CreateCheckoutSessionService.call(
        user: current_user,
        cart: session["#{checkout_type}_#{current_tenant.id}"].map(&:symbolize_keys),
        checkout_type:,
        currency: session["tenant_#{current_tenant.id}_currency"],
        stripe_payment_mode:
      )
      # render this as json
      render json: { clientSecret: stripe_session.client_secret }.to_json
    end

    private

    def stripe_payment_mode
      Stripe::PaymentModeService.call(
        cart_products
      )
    end

    def cart_products
      ::Product.find(
        current_cart.pluck(:product_id)
      )
    end

    def checkout_type
      params[:checkout_type].to_sym || :direct_buy
    end

    def current_cart
      @current_cart ||= session["#{checkout_type}_#{current_tenant.id}"].map(&:symbolize_keys)
    end
  end
end
