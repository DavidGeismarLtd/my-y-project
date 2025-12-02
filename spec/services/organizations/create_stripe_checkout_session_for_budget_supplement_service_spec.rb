require 'rails_helper'

RSpec.describe Organizations::CreateStripeCheckoutSessionForBudgetSupplementService do
  include Rails.application.routes.url_helpers
  let(:account) do
    create(
      :account,
      :with_global_config,
      :with_default_currency_eur, :with_default_language_fr,
      human_name: 'test account'
    )
  end
  let(:shop) { create(:shop, account:) }
  let(:organization) { create(:organization, account:) }
  let(:organization_id) { organization.id }
  let(:organization_owner) { create(:organization_owner, account:, organization:) }
  let(:organization_owner_id) { organization_owner.id }
  let(:requested_budget) { 1000 }
  let(:organization_id) { organization.id }
  let(:line_items) do
    [
      {
        price_data: {
          currency: account.default_currency_code,
          product_data: {
            name: I18n.t(
              'checkout.organizations.add_budget',
              requested_budget: requested_budget.to_i * 100,
              account_name: 'test account'
            )
          },
          unit_amount: 100_000
        },
        quantity: 1
      }
    ]
  end
  let(:stripe_customer_id) { 'stripe_id' }
  let(:application_fee_amount) { 10 }
  let(:expected_stripe_params) do
    {
      customer: stripe_customer_id,
      customer_update: {
        name: 'auto',
        address: 'auto'
      },
      billing_address_collection: 'required',
      line_items:,
      mode: 'payment',
      success_url: thank_you_url(host: account.app_host),
      cancel_url: organization_url(I18n.locale, organization.id,
                                   host: account.app_host),
      locale: 'fr',
      submit_type: 'pay',
      payment_intent_data: {
        application_fee_amount:
      },
      tax_id_collection: {
        enabled: true
      },
      metadata: {
        user_id: organization_owner_id,
        account_id: account.id,
        kind: 'budget_addition',
        organization_id:,
        requested_budget: 100_000
      }
    }
  end
  subject do
    Organizations::CreateStripeCheckoutSessionForBudgetSupplementService.call(
      user: organization_owner,
      account:,
      organization:,
      requested_budget:
    )
  end

  it 'calls stripe checkout session create with correct params' do
    allow(ApplicationFeeCalculator).to receive(:call).and_return(application_fee_amount)
    allow(Stripe::FindOrCreateCustomerService).to receive(:call).and_return(stripe_customer_id)
    expect(
      Stripe::Checkout::Session
    ).to receive(:create).with(
      expected_stripe_params,
      {
        api_key: ENV.fetch('STRIPE_PLATFORM_TEST_SECRET_KEY', nil),
        stripe_account: ENV.fetch('STRIPE_PLATFORM_ACCOUNT_ID', nil)
      }
    )
    subject
  end
end
