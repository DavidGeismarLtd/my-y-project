# ensures that it is the stripe webhook that emitted the event
module Stripe
  class ConstructEventService < ApplicationService
    attr_accessor :request, :account

    def initialize(request:, account:)
      self.request = request
      self.account = account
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
      # here it doesnt matter if the payment is in test mode
      # the only thing that matter is if the account is test or not
      @webhook_env_var ||= account.stripe_account_mode_live? ? 'STRIPE_WEBHOOK_LIVE_SECRET' : 'STRIPE_WEBHOOK_TEST_SECRET'
    end
  end
end
