# ensures that it is the stripe webhook that emitted the event
module Stripe
  class ConstructEventService < ApplicationService
    attr_accessor :request, :connected_account, :stripe_account_mode

    def initialize(request:, account:, stripe_account_mode: 'live')
      self.request = request
      self.account = account
      self.stripe_account_mode = stripe_account_mode
      super()
    end

    def call
      Stripe::Webhook.construct_event(
        request.body.read,
        sig_header,
        webhook_signature
      )
    end

    private

    def sig_header
      request.env['HTTP_STRIPE_SIGNATURE']
    end

    def webhook_signature
      if connected_account?
        ENV.fetch(webhook_signature_env_var)
      else
        standalone_account_webhook_signature
      end
    end

    def connected_account?
      account.base_account?
    end

    def webhook_signature_env_var
      if connected_account?
        stripe_account_mode == 'live' ? 'STRIPE_WEBHOOK_LIVE_SECRET' : 'STRIPE_WEBHOOK_SIGNATURE_PRODUCTION_TEST_ACCOUNT_SECRET'
      end
    end

    def standalone_account_webhook_signature
      account.stripe_webhook_signature
    end
  end
end
