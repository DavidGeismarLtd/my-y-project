class CustomerPortalSessionsController < ApplicationController
  include StripeSupport
  def create
    redirect_to stripe_portal_session.url, allow_other_host: true
  end

  private

  def stripe_portal_session
    Stripe::BillingPortal::Session.create(
      stripe_billing_portals_params,
      stripe_headers(account: current_user.account)
    )
  end

  def stripe_billing_portals_params
    {
      customer: stripe_customer_id,
      return_url: profile_url
    }
  end

  def stripe_customer_id
    return current_user.stripe_live_id if current_user.stripe_live_id

    current_user.stripe_test_id
  end
end
