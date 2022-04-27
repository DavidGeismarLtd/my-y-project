class CustomerPortalSessionsController < ApplicationController
  def create
    portal_session = Stripe::BillingPortal::Session.create({
                                                             customer: current_user.stripe_id,
                                                             return_url: profile_url
                                                           },
                                                           { stripe_account: current_user.account.stripe_account['id'] })
    redirect_to portal_session.url
  end
end
