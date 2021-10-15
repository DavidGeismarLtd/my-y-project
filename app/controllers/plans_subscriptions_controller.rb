class PlansSubscriptionsController < ApplicationController
  skip_before_action :authenticate_user!
  skip_before_action :set_global_editables
  before_action :set_account, :set_plan

  def success_redirect
    # in staging we create test account, in prod prod account
    ActsAsTenant.without_tenant do
      Stripe.api_key = stripe_platform_secret_key

      return unless @plan && @account

      puts "Mandate: #{gcl_redirect_flow.links.mandate}"
      # Save this mandate ID for the next section.
      puts "Customer: #{gcl_redirect_flow.links.customer}"
      # 40 - 1
      # Display a confirmation page to the customer, telling them their Direct Debit has been
      # set up. You could build your own, or use ours, which shows all the relevant
      # information and is translated into all the languages we support.
      puts "Confirmation URL: #{gcl_redirect_flow.confirmation_url}"
      create_subscription
      redirect_to gcl_redirect_flow.confirmation_url
    end
  end

  private

  def stripe_platform_secret_key
    env_var = Rails.env.production? ? 'STRIPE_PLATFORM_SECRET_KEY' : 'STRIPE_PLATFORM_TEST_SECRET_KEY'
    ENV.fetch(env_var)
  end

  def gcl_redirect_flow
    @redirect_flow ||= gcl_client.redirect_flows.complete(
      params['redirect_flow_id'],
      params: { session_token: "plan-#{@plan.id}-account-#{@account.id}" }
    )
  end

  def gcl_client
    @gcl_client ||= GoCardlessPro::Client.new(
      access_token: ENV['GC_ACCESS_TOKEN'],
      environment: :sandbox
    )
  end

  def set_account
    @account = Account.find(params[:account_id])
    logger.debug "set_account account: #{@account.attributes.inspect}"
  end

  def set_plan
    @plan = Plan.find(params[:plan_id])
  end

  def create_subscription
    create_plan_subscription
    create_account_dependencies
  end

  def create_account_dependencies
    logger.debug "account: #{@account.attributes.inspect}"
    account_owner = AccountOwner.new(
      email: @account.email,
      account: @account
    )
    account_owner.skip_confirmation!
    account_owner.save(validate: false)
    @account.update(account_owner_id: account_owner.id)
    @account.create_global_config!(
      stripe_account: stripe_account,
      stripe_account_link: stripe_account_link
    )
    @account.create_app_style!
    @account.shops.create!(
      currency: 'EUR',
      locale: 'fr'
    )
    @account.create_page_and_fields
    @account.account_owner.invite!
    @account.update(status: 'deployed')
  end

  def create_plan_subscription
    @account.plans_subscriptions.create(
      plan: @plan,
      gcl_links: gcl_redirect_flow.links,
      gcl_subscription_id: gcl_subscription.id
    )
  end

  def stripe_account
    @stripe_account ||= Stripe::Account.create(
      type: 'standard',
      country: 'FR',
      email: @account.email
    )
  end

  def stripe_account_link
    @stripe_account_link ||= Stripe::AccountLink.create(
      account: stripe_account.id,
      refresh_url: generate_stripe_account_link_url(
        protocol: 'https',
        stripe_account_id: stripe_account['id'],
        domain: ENV['PLATFORM_ROOT_DOMAIN'],
        subdomain: nil
      ),
      return_url: ENV['MARKETING_SITE'],
      type: 'account_onboarding'
    )
  end

  def gcl_subscription
    @gcl_subscription ||= gcl_client.subscriptions.create(
      params: {
        amount: @plan.price_cents, # 15 GBP in pence
        currency: 'EUR',
        interval_unit: 'monthly',
        day_of_month: charge_subscription_day,
        links: {
          mandate: gcl_redirect_flow.links.mandate
          # Mandate ID from the last section
        },
        metadata: {
          subscription_number: "sub-#{@account.name.underscore}-#{@account.id}"
        }
      },
      headers: {
        'Idempotency-Key' => 'random_subscription_specific_string'
      }
    )
  end

  def charge_subscription_day
    current_day = Date.today.day
    return current_day if 28 >= current_day

    -1
  end
end
