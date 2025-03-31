module Stripe
  module AccountSupport
    extend ActiveSupport::Concern

    included do
      enum stripe_checkout_ui_mode: {
        hosted_page: 'hosted_page',
        embedded: 'embedded'
      }, _prefix: :stripe_checkout_ui_mode

      enum stripe_account_kind: {
        connected: 'connected',
        standalone: 'standalone'
      }, _prefix: :stripe_account_kind
      
      enum stripe_account_mode: { test: 'test', live: 'live' }, _prefix: :stripe_account_mode
    end
  end
end
