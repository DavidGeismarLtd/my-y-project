module Stripe
  class CheckoutSessionParamsBuilder
    def new(user:, cart:, checkout_type:, cancel_url: nil, success_url: nil)
      @user = user
      @account = @user.account
      @checkout_type = checkout_type
      @shop = @account.shop
      @cart = cart
      @cancel_url = cancel_url
      @success_url = success_url
    end

    def stripe_checkout_session_params
      return base_stripe_params.merge(subscription_params) if stripe_checkout_mode == 'subscription'

      base_stripe_params.merge(payment_params) if stripe_checkout_mode == 'payment'
    end

    private

    def base_stripe_params
      {
        billing_address_collection: 'required',
        payment_method_types: %w[card sepa_debit],
        line_items: stripe_line_items,
        mode: stripe_checkout_mode,
        success_url: success_url_with_default,
        cancel_url: cancel_url_with_default,
        locale: I18n.locale.to_s,
        metadata: stripe_metadata,
        allow_promotion_codes: true,
        tax_id_collection: {
          enabled: true
        }
      }
    end
  end
end
