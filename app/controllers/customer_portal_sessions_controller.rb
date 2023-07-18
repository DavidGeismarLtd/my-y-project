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

  # def stripe_portal_configuration
  #   Stripe::BillingPortal::Configuration.create(
  #     stripe_portial_configuration_params,
  #     stripe_headers(account: current_user.account)
  #   })
  # end

  # def stripe_portial_configuration_params
  #   {
  #     features: {
  #       subscription_update: {
  #         enabled: current_user.organization_owner?
  #       }
  #     }
  #   }
  # end

  def stripe_billing_portals_params
    {
      customer: stripe_customer_id,
      return_url: profile_url,
      configuration: stripe_portal_configuration.id,
      locale: I18n.locale
    }
  end

  def stripe_portal_configuration_id
    return account.stripe_customer_portal_configuration_organization_id if current_user.organization_owner?

    account.stripe_customer_portal_configuration_user_id
  end

  def stripe_customer_id
    return current_user.stripe_live_id if current_user.stripe_live_id

    current_user.stripe_test_id
  end
end
