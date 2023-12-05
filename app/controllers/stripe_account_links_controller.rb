class StripeAccountLinksController < ApplicationController
  skip_before_action :authenticate_user!

  def generate_link
    ActsAsTenant.without_tenant do
      global_config = GlobalConfig.where("stripe_account>>'id' = '#{params[:stripe_account_id]}'").first
      return unless global_config

      account = global_config.account
      Stripe.api_key = stripe_platform_secret_key(account.stripe_account_mode)

      account_link = Stripe::AccountLink.create(
        account: params[:stripe_account_id],
        refresh_url: generate_stripe_account_link_url(
          protocol: 'https',
          stripe_account_id: params[:stripe_account_id],
          host: ENV.fetch('PLATFORM_ROOT_DOMAIN', nil)
        ),
        return_url: new_user_session_url(
          protocol: 'https',
          host: account.domain,
          subdomain: account.subdomain,
          from_redirection: 'stripe'
        ),
        type: 'account_onboarding'
      )
      redirect_to account_link['url']
    end
  end

  private

  def stripe_platform_secret_key(account_mode)
    env_var = account_mode == 'live' ? 'STRIPE_PLATFORM_SECRET_KEY' : 'STRIPE_PLATFORM_TEST_SECRET_KEY'
    ENV.fetch(env_var)
  end
end
