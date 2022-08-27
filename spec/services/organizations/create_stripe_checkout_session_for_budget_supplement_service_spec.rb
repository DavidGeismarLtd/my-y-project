require 'rails_helper'

RSpec.describe Organizations::CreateStripeCheckoutSessionForBudgetSupplementService do
  include Rails.application.routes.url_helpers
  let(:account) do
    create(
      :account,
      :with_global_config,
      human_name: 'test account'
    )
  end
  let(:shop) { create(:shop, account: account) }
  let(:organization) { create(:organization, account: account) }
  let(:organization_id) { organization.id }
  let(:organization_owner) { create(:organization_owner, account: account) }
  let(:organization_owner_id) { organization_owner.id }
  let(:requested_budget) { 1000 }
  let(:organization_id) { organization.id }
  let(:line_items) do
    [
      {
        price_data: {
          currency: shop.currency,
          product_data: {
            name: I18n.t(
              'partners.credits_checkout.product_denomination',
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
      payment_method_types: ['card'],
      line_items: line_items,
      mode: 'payment',
      success_url: thank_you_url(host: account.app_host),
      cancel_url: organization_url(organization_id,
                                   host: account.app_host),
      locale: 'fr',
      submit_type: 'pay',
      payment_intent_data: {
        application_fee_amount: application_fee_amount
      },
      tax_id_collection: {
        enabled: true
      },
      metadata: {
        user_id: organization_owner_id,
        account_id: account.id,
        kind: 'budget_addition',
        organization_id: organization_id,
        requested_budget: 100_000
      }
    }
  end
  subject do
    Organizations::CreateStripeCheckoutSessionForBudgetSupplementService.call(
      user: organization_owner,
      account: account,
      organization_id: organization_id,
      requested_budget: requested_budget
    )
  end

  it 'calls stripe checkout session create with correct params' do
    allow(ApplicationFeeCalculator).to receive(:call).and_return(application_fee_amount)
    allow(Stripe::FindOrCreateCustomerService).to receive(:call).and_return(stripe_customer_id)
    expect(
      Stripe::Checkout::Session
    ).to receive(:create).with(
      expected_stripe_params,
      { stripe_account: 'acct_1IsyEcKKjaxwtHS6' }
    )
    subject
  end
end
