module Stripe
  module AccountSupport
    extend ActiveSupport::Concern

    included do
      enum stripe_checkout_ui_mode: {
        hosted_page: 'hosted_page',
        embedded: 'embedded'
      }, _prefix: :stripe_checkout_ui_mode

      enum stripe_account_type: {
        connected: 'connected',
        standard: 'standard'
      }, _prefix: :stripe_account_type
    end
  end
end
