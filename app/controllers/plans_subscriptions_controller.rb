class PlansSubscriptionsController < ApplicationController
  skip_before_action :authenticate_user!
  skip_before_action :set_global_editables
  before_action :set_account

  def success_redirect
    client = GoCardlessPro::Client.new(
      access_token: ENV['GC_ACCESS_TOKEN'],
      environment: :sandbox
    )

    account = Account.find_by(id: params[:account_id])
    plan = Plan.find_by(id: params[:plan_id])
    return unless plan && account

    redirect_flow = client.redirect_flows.complete(
      params['redirect_flow_id'],
      params: { session_token: "plan-#{plan.id}-account-#{account.id}" }
    )
    puts "Mandate: #{redirect_flow.links.mandate}"
    # Save this mandate ID for the next section.
    puts "Customer: #{redirect_flow.links.customer}"
    # 40 - 1
    # Display a confirmation page to the customer, telling them their Direct Debit has been
    # set up. You could build your own, or use ours, which shows all the relevant
    # information and is translated into all the languages we support.
    puts "Confirmation URL: #{redirect_flow.confirmation_url}"
    create_subscription(
      client,
      account,
      plan,
      redirect_flow.links,
      option
    )
    redirect_to redirect_flow.confirmation_url
  end

  private

  def set_account; end

  def create_subscription(client, account, plan, links, _option)
    price = plan.price_cents
    create_subscription(client, price, charge_subscription_day, links)
    create_account_owner(account)
    stripe_account = create_stripe_account(account)
    account_link = generate_account_link(stripe_account)
    create_account_dependencies(account)
  end

  def create_account_dependencies(account)
    account.create_global_config(
      stripe_account: stripe_account,
      stripe_account_link: account_link
    )
    account.create_app_style
    account.create_page_and_fields
    account_owner.invite!
    account.update(status: 'deployed')
  end

  def create_stripe_account(account)
    Stripe::Account.create(
      type: 'standard',
      country: 'FR',
      email: account.email
    )
  end

  def generate_account_link
    Stripe::AccountLink.create(
      account: stripe_account.id,
      refresh_url: generate_stripe_account_link_url(
        stripe_account_id: stripe_account['id'],
        domain: ENV['PLATFORM_ROOT_DOMAIN'],
        subdomain: nil
      ),
      return_url: ENV['MARKETING_SITE'],
      type: 'account_onboarding'
    )
  end

  def create_account_owner(account)
    account_owner = AccounOwner.new(email: account.email, account: account)
    account_owner.save(validate: false)
    account.account_owner = account_owner
    account.save
  end

  def create_subscription(client, price, charge_subscription_day, links)
    client.subscriptions.create(
      params: {
        amount: price, # 15 GBP in pence
        currency: 'EUR',
        interval_unit: 'monthly',
        day_of_month: charge_subscription_day,
        links: {
          mandate: links.mandate
          # Mandate ID from the last section
        },
        metadata: {
          subscription_number: 'ABC1234'
        }
      },
      headers: {
        'Idempotency-Key' => 'random_subscription_specific_string'
      }
    )
    PlansSubscription.create(
      account: account,
      plan: plan,
      gcl_links: links,
      gcl_subscription_id: subscription.id
    )
  end

  def charge_subscription_day
    current_day = Date.today.day
    return current_day if 28 >= current_day

    -1
  end
end
