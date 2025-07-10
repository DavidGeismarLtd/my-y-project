class StripeAccountLinksController < ApplicationController
  skip_before_action :authenticate_user!
  skip_before_action :set_locale

  def generate_link
    redirect_to stripe_account_link['url'], allow_other_host: true
  end

  private

  def stripe_account_link
    @stripe_account_link ||= Stripe::AccountLink.create({
                                                          account: params[:stripe_account_id],
                                                          refresh_url: stripe_refresh_url,
                                                          return_url: stripe_return_url,
                                                          type: 'account_onboarding'
                                                        },
                                                        {
                                                          stripe_account: ENV.fetch('STRIPE_PLATFORM_ACCOUNT_ID'),
                                                          api_key: stripe_platform_secret_key(account.stripe_account_mode)
                                                        })
  end

  def stripe_refresh_url
    @stripe_refresh_url ||= generate_stripe_account_link_url(
      protocol: 'https',
      stripe_account_id: params[:stripe_account_id],
      host: ENV.fetch('PLATFORM_ROOT_DOMAIN', nil)
    )
  end

  def stripe_return_url
    stripe_connected_account_registration_completed_url(
      protocol: 'https',
      host: ENV.fetch('APP_DOMAIN', nil),
      subdomain: 'app',
      stripe_account_id: params[:stripe_account_id],
      from_redirection: 'stripe'
    )
  end

  def global_config
    ActsAsTenant.without_tenant do
      @global_config ||= GlobalConfig.where("stripe_account->>'id' = ?", params[:stripe_account_id]).first
    end
  end

  def account
    @account ||= global_config.account
  end

  def stripe_platform_secret_key(account_mode)
    env_var = account_mode == 'live' ? 'STRIPE_PLATFORM_SECRET_KEY' : 'STRIPE_PLATFORM_TEST_SECRET_KEY'
    ENV.fetch(env_var)
  end
end
