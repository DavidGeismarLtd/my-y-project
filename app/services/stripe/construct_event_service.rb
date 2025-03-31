# ensures that it is the stripe webhook that emitted the event
module Stripe
  class ConstructEventService < ApplicationService
    attr_accessor :request, :account, :stripe_event_mode

    # not really the account_mode here but the event_mode
    def initialize(request:, account:, stripe_event_mode: 'live')
      self.request = request
      self.account = account
      self.stripe_event_mode = stripe_event_mode

      # log stripe event mode
      Rails.logger.info "Stripe event mode: #{stripe_event_mode}"
      super()
    end

    def call
      Rails.logger.info "in ConstructEventService call account: #{account.name}"
      Rails.logger.info "in ConstructEventService call account stripe kind #{account.stripe_account_kind}"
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
      Rails.logger.info "in webhook_signature"
      if account.stripe_account_kind_connected?
        Rails.logger.info "in webhook_signature connected"
        ENV.fetch(webhook_signature_env_var)
      else
        Rails.logger.info "in standalone_account_webhook_signature"
        standalone_account_webhook_signature
      end
    end

    def webhook_signature_env_var
      if account.stripe_account_kind_connected?
        stripe_event_mode == 'live' ? 'STRIPE_WEBHOOK_LIVE_SECRET' : 'STRIPE_WEBHOOK_SIGNATURE_PRODUCTION_TEST_ACCOUNT_SECRET'
      end
    end

    def standalone_account_webhook_signature
      if stripe_event_mode == 'live'
        Rails.logger.info "standalone_account_webhook_signature Stripe account mode: ture mode: live"
        account.live_stripe_webhook_signature
      else
        Rails.logger.info "in standalone_account_webhook_signature mode: test"
        account.test_stripe_webhook_signature
      end
    end
  end
end
