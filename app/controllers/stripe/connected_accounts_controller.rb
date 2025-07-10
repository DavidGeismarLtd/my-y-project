module Stripe
  class ConnectedAccountsController < ApplicationController
    skip_before_action :authenticate_user!
    skip_before_action :set_locale

    def registration_completed
      ActsAsTenant.without_tenant do
        global_config = GlobalConfig.where("stripe_account ->> 'id' = ?", params[:stripe_account_id]).first

        raise 'NoGlobalConfigFoundForStripeAccount' if global_config.nil?

        account = global_config.account

        account.update(stripe_active: true)

        flash[:notice] = I18n.t('stripe.connected_accounts.registration_completed')

        redirect_to(products_url(
                      subdomain: account.subdomain,
                      host: account.domain,
                      protocol: Rails.env.production? ? 'https' : 'http',
                      port: Rails.env.production? ? nil : 3000
                    ),
                    allow_other_host: true)
      end
    end

    private

    def stripe_account
      @stripe_account ||= Stripe::Account.retrieve(
        params[:stripe_account_id],
        stripe_headers
      )
    end

    def stripe_headers
      {
        stripe_account: params[:stripe_account_id],
        api_key: stripe_secret_key
      }
    end

    def stripe_secret_key
      if Rails.env.production?
        ENV.fetch('STRIPE_PLATFORM_SECRET_KEY')
      else
        ENV.fetch('STRIPE_PLATFORM_TEST_SECRET_KEY')
      end
    end
  end
end
