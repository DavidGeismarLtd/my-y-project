class PlanSubscriptionsController < ApplicationController
  skip_before_action :authenticate_user!

  def success_redirect
    client = GoCardlessPro::Client.new(
      access_token: ENV['GC_ACCESS_TOKEN'],
      environment: :sandbox
    )

    account = Account.find(params[:account_id])
    plan = Plan.find(params[:plan_id])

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
    create_subscription(client, account, plan, redirect_flow.links)
    redirect_to redirect_flow.confirmation_url
  end

  private

  def create_subscription(client, account, plan, links)
    subscription = client.subscriptions.create(
      params: {
        amount: plan.price_in_cents, # 15 GBP in pence
        currency: 'EUR',
        interval_unit: 'monthly',
        day_of_month: Date.today.day,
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
    ps = PlanSubscription.new(
      account_id: account.id,
      plan_id: plan.id,
      gcl_links: links,
      gcl_subscription_id: subscription.id
    )
    admin = Administrator.new(email: account.email, account_id: account.id)
    admin.save(validate: false)
    account.account_owner = admin
    if account.save! && ps.save!
      response = Stripe::Account.create({
                                          type: 'standard',
                                          country: 'FR',
                                          email: account.email
                                        })
      binding.pry
      account.create_page_and_fields
      admin.invite!
    end
  end
end
