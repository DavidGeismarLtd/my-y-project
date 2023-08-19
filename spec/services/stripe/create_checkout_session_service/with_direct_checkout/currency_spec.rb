require 'rails_helper'
require_relative '../shared_context'

RSpec.describe Stripe::CreateCheckoutSessionService do
  include_context 'stripe_create_checkout_session_service_context'

  let(:account) do
    create(:account, :with_default_currency_eur, :with_currency_usd, :with_default_language_fr,
           lms_type: 'three_sixty_learning')
  end

  context 'requested currency matches product default currency' do
    it 'calls Stripe::Checkout::Session#create currency EUR' do
      expect(Stripe::Checkout::Session).to receive(:create) do |args|
        expect(args[:currency]).to eq('EUR')
      end
      subject
    end
  end

  context 'requested currency matches product price_cents_currencies currency' do
    let(:currency) { 'USD' }
    let(:product) do
      create(
        :product,
        account:,
        stripe_test_price_id: 'price_1LXyZKKKjaxwtHS65iAm8zHx',
        stripe_live_price_id: 'price_1LXyZKKKjaxwtHS65iAm8zHx',
        acquisition_mode:,
        price_recurring_interval:,
        default_price_without_tax_cents: 10_000,
        sessions_selection_mode: 'automatic_next_earliest_future_start_date',
        learning_item: program,
        price_cents_currencies: [build(:product_price, currency: 'USD', price_without_tax_cents: 10_000,
                                                       price_with_tax_cents: 12_000)]
      )
    end
    it 'calls Stripe::Checkout::Session#create currency EUR' do
      expect(Stripe::Checkout::Session).to receive(:create) do |args|
        expect(args[:currency]).to eq('USD')
      end
      subject
    end
  end

  context 'requested currency does not match product currency' do
    let(:currency) { 'USD' }

    it 'calls Stripe::Checkout::Session#create with account default currency EUR' do
      expect(Stripe::Checkout::Session).to receive(:create) do |args|
        expect(args[:currency]).to eq('EUR')
      end
      subject
    end
  end
end
