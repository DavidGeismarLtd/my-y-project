class CustomerPortalSessionsController < ApplicationController
  include StripeSupport
  def create
    redirect_to stripe_portal_session.url, allow_other_host: true
  end

  private

  #  we should have a global param at the account level to determine the configuration
  #  if test -> stripe_test_customer_id and requested_mode test
  # if live -> stripe_live_customer_id and requested_mode live
  def stripe_portal_session
    Stripe::BillingPortal::Session.create(
      stripe_billing_portals_params,
      stripe_headers(account: current_user.account, requested_mode:)
    )
  end

  def stripe_billing_portals_params
    {
      customer: stripe_customer_id,
      return_url: profile_url,
      locale: I18n.locale.to_s
    }.merge(stripe_portal_configuration_params)
  end

  def stripe_portal_configuration_params
    if current_user.customer?
      return { configuration: current_tenant.individual_stripe_customer_portal_configuration_id }
    end

    {}
  end

  def requested_mode
    if current_user.respond_to?(:organization) && (current_user.organization && current_user.organization.stripe_live_customer_id)
      return 'live'
    end

    return 'live' if current_tenant.stripe_account_mode_live? && current_user.stripe_live_customer_id

    'test'
  end

  def stripe_customer_id
    if current_tenant.stripe_account_mode_test?
      return current_user.organization.stripe_test_customer_id if current_user.respond_to?(:organization)

      return current_user.stripe_test_customer_id

    end

    if current_user.respond_to?(:organization) && (current_user.organization && current_user.organization.stripe_live_customer_id)
      return current_user.organization.stripe_live_customer_id
    end

    return current_user.stripe_live_customer_id if current_user.stripe_live_customer_id

    if current_user.respond_to?(:organization) && (current_user.organization && current_user.organization.stripe_test_customer_id)
      return current_user.organization.stripe_test_customer_id
    end

    return unless current_user.stripe_test_customer_id

    current_user.stripe_test_customer_id
  end
end
