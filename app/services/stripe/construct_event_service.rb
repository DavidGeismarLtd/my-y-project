# ensures that it is the stripe webhook that emitted the event
module Stripe
  class ConstructEventService < ApplicationService
    attr_accessor :request, :connected_account

    def initialize(request:, connected_account: true)
      self.request = request
      self.connected_account = connected_account
      super()
    end

    def call
      Stripe::Webhook.construct_event(
        request.body.read,
        sig_header,
        ENV.fetch(webhook_env_var)
      )
    end

    private

    def sig_header
      request.env['HTTP_STRIPE_SIGNATURE']
    end

    def webhook_env_var
      if connected_account
        'STRIPE_WEBHOOK_LIVE_SECRET'
      else
        'STRIPE_WEBHOOK_PLATFORM_ACCOUNT_SECRET'
      end
      # @webhook_env_var ||= account.stripe_account_mode_live? ? 'STRIPE_WEBHOOK_LIVE_SECRET' : 'STRIPE_WEBHOOK_TEST_SECRET'
    end
  end
end
