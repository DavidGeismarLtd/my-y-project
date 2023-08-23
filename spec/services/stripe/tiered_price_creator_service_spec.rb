# spec/services/stripe/tiered_price_creator_service_spec.rb

require 'rails_helper'

RSpec.describe Stripe::TieredPriceCreatorService do
  describe '#call' do
    let(:account) { create(:account, :with_global_config, :with_default_currency_eur) }
    let(:product) do
      create(
        :product,
        account:,
        stripe_test_product_id: 'test_product_id',
        acquisition_mode: 'tiered_with_subscription',
        price_recurring_interval: 'month',
        price_tiers: [
          build(:price_tier, min: 1, max: 10, price_without_tax_cents: 1000, price_with_tax_cents: 1200),
          build(:price_tier, min: 11, max: nil, price_without_tax_cents: 900, price_with_tax_cents: 1080)
        ]
      )
    end
    let(:mode) { 'test' }
    let(:service) { described_class.new(product, mode) }
    let(:stripe_price) { OpenStruct.new(id: 'stripe_price_id') }

    before do
      allow(Stripe::Price).to receive(:create).and_return(stripe_price)
      allow(product).to receive(:update_column)
    end

    it 'creates the stripe price tiers with the correct attributes' do
      expected_tiers = [
        { unit_amount: 1000, up_to: 10 },
        { unit_amount: 900, up_to: 'inf' }
      ]

      expected_attributes = {
        currency: 'EUR',
        product: 'test_product_id',
        billing_scheme: 'tiered',
        recurring: { interval: 'month' },
        tiers_mode: 'volume',
        tiers: expected_tiers,
        tax_behavior: 'exclusive'
      }

      expect(Stripe::Price).to receive(:create).with(expected_attributes, anything)

      service.call
    end

    it 'updates the product with the new stripe price ID' do
      expect(product).to receive(:update_column).with("stripe_#{mode}_price_id", 'stripe_price_id')

      service.call
    end
  end
end
