class CustomerPortalSessionsController < ApplicationController
  include StripeSupport
  def create
    portal_session = Stripe::BillingPortal::Session.create({
                                                             customer: stripe_customer_id,
                                                             return_url: profile_url
                                                           },
                                                           {
                                                             stripe_account: current_user.account.stripe_account['id'],
                                                             api_key: stripe_platform_secret_key(current_user.account)
                                                           })
    redirect_to portal_session.url, allow_other_host: true
  end

  private

  def stripe_customer_id
    return current_user.stripe_live_id if current_user.stripe_live_id

    current_user.stripe_test_id
  end
end
