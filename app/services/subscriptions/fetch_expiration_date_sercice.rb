module Subscriptions
  class FetchExpirationDateService < ApplicationService
    include StripeSupport
    attr_accessor :account, :global_config, :subscription

    def initialize(account:, subscription:)
      self.account = account
      self.global_config = account.global_config
      self.subscription = subscription
      super()
    end

    def call
      case update_policy
        # that means that the update only starts applying from the next billing cycle
      when 'none'
        # we need to get the subscription end date of the billing cycle and apply the grace period
        Date.parse(subscription.current_period_end.to_s) + global_config.subscription_grace_period_in_days.days
      else
        Date.today + global_config.subscription_grace_period_in_days.days
      end
    end

    private

    def organization_billing_portal_config
      @organization_billing_portal_config ||= Stripe::BillingPortal::Configuration.list(
        stripe_billing_portals_params,
        stripe_headers(account: current_user.account)
      )
    end

    def update_policy
      organization_billing_portal_config[:data].first[:subscription_update][:prodration_behavior]
    end

    def stripe_billing_portals_params
      {
        limit: 1,
        is_default: true
      }
    end
  end
end
