module Organizations
  class CreateStripeCheckoutSessionForBudgetSupplementService < ApplicationService
    include StripeSupport
    include Rails.application.routes.url_helpers
    attr_accessor(
      :user,
      :account,
      :requested_budget,
      :organization_id
    )

    def initialize(user:, account:, requested_budget:, organization_id:)
      self.user = user
      self.account = account
      self.organization_id = organization_id
      self.requested_budget = requested_budget
      super()
    end

    def stripe_customer
      Stripe::FindOrCreateCustomerService.call(
        user,
        account.stripe_payment_mode
      )
    end

    def call
      create_stripe_checkout_session!
    end

    protected

    def create_stripe_checkout_session!
      Stripe::Checkout::Session.create(
        stripe_params,
        {
          stripe_account: account.stripe_account['id'],
          api_key: stripe_platform_secret_key(account)
        }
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
        line_items: line_items,
        mode: 'payment',
        success_url: thank_you_url(host: account.app_host),
        cancel_url: organization_url(organization_id,
                                     host: account.app_host),
        locale: account.default_locale,
        submit_type: 'pay',
        payment_intent_data: payment_intent_data,
        tax_id_collection: {
          enabled: true
        },
        metadata: metadata
      }
    end

    def metadata
      {
        user_id: user.id,
        account_id: account.id,
        kind: 'budget_addition',
        organization_id: organization_id,
        requested_budget: requested_budget.to_i * 100
      }
    end

    def payment_intent_data
      {
        application_fee_amount: ::ApplicationFeeCalculator.call(
          account.shop,
          requested_budget.to_i * 100
        )
      }
    end

    def line_items
      [
        {
          price_data: price_data,
          quantity: 1
        }
      ]
    end

    def price_data
      {
        currency: account.shop.currency,
        product_data: product_data,
        unit_amount: requested_budget.to_i * 100
      }
    end

    def product_data
      { name: product_name }
    end

    def product_name
      I18n.t(
        'checkout.organizations.add_budget',
        requested_budget: requested_budget.to_i * 100,
        account_name: account.human_name
      )
    end
  end
end
