module Organizations
  class CreateStripeCheckoutSessionForBudgetSupplementService < ApplicationService
    include StripeSupport
    include Rails.application.routes.url_helpers

    def initialize(user:, account:, requested_budget:, organization_id:)
      @user = user
      @account = account
      @organization_id = organization_id
      @requested_budget = requested_budget
    end

    def stripe_customer
      StripeFindOrCreateCustomerService.new(@user).perform
    end

    def call
      Stripe.api_key = stripe_platform_secret_key(@account)
      Stripe::Checkout::Session.create(
        stripe_params,
        { stripe_account: @account.stripe_account['id'] }
      )
    end

    def stripe_params
      {
        customer: stripe_customer,
        customer_update: {
          name: 'auto',
          address: 'auto'
        },
        billing_address_collection: 'required',
        payment_method_types: ['card'],
        line_items: format_items,
        mode: 'payment',
        success_url: thank_you_url(host: @account.app_host),
        cancel_url: organization_url(@organization_id,
                                     host: @account.app_host),
        locale: @account.default_locale,
        submit_type: 'pay',
        payment_intent_data: {
          application_fee_amount: ::ApplicationFeeCalculator.call(
            @account.shop,
            @requested_budget.to_i * 100
          )
        },
        tax_id_collection: {
          enabled: true
        },
        metadata: {
          user_id: @user.id,
          account_id: @account.id,
          kind: 'budget_addition',
          organization_id: @organization_id,
          requested_budget: @requested_budget.to_i * 100
        }
      }
    end

    def format_items
      [
        {
          price_data: {
            currency: @account.shop.currency,
            product_data: {
              name: I18n.t(
                'partners.credits_checkout.product_denomination',
                requested_budget: @requested_budget.to_i * 100,
                account_name: @account.human_name
              )
            },
            unit_amount: @requested_budget.to_i * 100
          },
          quantity: 1
        }
      ]
    end
  end
end
