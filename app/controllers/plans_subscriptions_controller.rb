class PlansSubscriptionsController < ApplicationController
  skip_before_action :authenticate_user!
  skip_before_action :set_global_editables

  def success_redirect
    client = GoCardlessPro::Client.new(
      access_token: ENV['GC_ACCESS_TOKEN'],
      environment: :sandbox
    )

    account = Account.find_by(id: params[:account_id])
    plan = Plan.find_by(id: params[:plan_id])
    option = AppOption.find_by(id: params[:option_id]) if params[:option_id]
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
    create_subscription(client, account, plan, redirect_flow.links, option)
    redirect_to redirect_flow.confirmation_url
  end

  private

  def create_subscription(client, account, plan, links, option)
    price = plan.price_cents
    price += option.price_cents if option
    subscription = client.subscriptions.create(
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
    ps = PlansSubscription.new(
      account_id: account.id,
      plan_id: plan.id,
      gcl_links: links,
      gcl_subscription_id: subscription.id
    )
    AppOptionsSubscription.create!(account_id: account.id, app_option_id: option.id) if option

    admin = Administrator.new(email: account.email, account_id: account.id)
    admin.save(validate: false)
    account.account_owner = admin
    return unless account.save! && ps.save!

    stripe_account = Stripe::Account.create({
                                              type: 'standard',
                                              country: 'FR',
                                              email: account.email
                                            })
    account_link = Stripe::AccountLink.create({
                                                account: stripe_account.id,
                                                refresh_url: generate_stripe_account_link_url(
                                                  stripe_account_id: stripe_account['id'],
                                                  domain: 'app.yunoo.io',
                                                  subdomain: nil
                                                ),
                                                return_url: ENV['MARKETING_SITE'],
                                                type: 'account_onboarding'
                                              })

    link = Stripe::AccountLink.create({
                                        account: 'acct_1Idy7ABUpQQtI4b4',
                                        refresh_url: 'https://www.yunoo.io',
                                        return_url: 'https://www.yunoo.io',
                                        type: 'account_onboarding'
                                      })

    GlobalConfig.create!(
      stripe_account: stripe_account,
      stripe_account_link: account_link,
      account_id: account.id
    )
    AppStyle.create!(
      account_id: account.id
    )
    account.create_page_and_fields
    admin.invite!
    account.update(status: 'deployed')
  end

  def charge_subscription_day
    current_day = Date.today.day
    return current_day if 28 >= current_day

    -1
  end
end
