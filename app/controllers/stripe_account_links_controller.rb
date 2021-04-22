class StripeAccountLinksController < ApplicationController
  skip_before_action :authenticate_user!
  def generate_link
    account_link = Stripe::AccountLink.create({
                                                account: params[:stripe_account_id],
                                                refresh_url: generate_stripe_account_link_url(stripe_account_id: params[:stripe_account_id]),
                                                return_url: ENV['MARKETING_SITE'],
                                                type: 'account_onboarding'
                                              })
    redirect_to account_link['url']
  end
end
