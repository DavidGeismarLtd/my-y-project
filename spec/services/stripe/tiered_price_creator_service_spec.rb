# spec/services/stripe/tiered_price_creator_service_spec.rb

require 'rails_helper'

RSpec.describe Stripe::TieredPriceCreatorService do
  describe '#call' do
    let(:account) { create(:account, :with_global_config, :with_default_currency_eur) }
    let(:product) { create(:product, account:) }
    let(:mode) { 'example_mode' }
    let(:service) { described_class.new(product, mode) }
    let(:stripe_price) { instance_double('Stripe::Price', id: 'stripe_price_id') }

    before do
      allow(Stripe::Price).to receive(:create).and_return(stripe_price)
      allow(product).to receive(:update_column)
    end

    it 'creates the stripe price tiers with the correct attributes' do
      expected_tiers = product.ordered_price_tiers.each_with_object([]).with_index do |(tier, stripe_tiers), index|
        max = index == product.price_tiers.length - 1 ? 'inf' : tier.max
        stripe_tiers << { unit_amount: tier.price_without_tax_cents, up_to: max }
      end

      expected_attributes = {
        currency: product.account.default_currency_code,
        product: product.send("stripe_#{mode}_product_id"),
        billing_scheme: 'tiered',
        recurring: { interval: product.price_recurring_interval },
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
