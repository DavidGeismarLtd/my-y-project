require 'rails_helper'

RSpec.describe Stripe::CreatePriceService do
  describe '.call' do
    let(:account) do
      create(:account, :with_global_config)
    end
    let!(:shop) { create(:shop, currency: 'EUR', account:) }
    let(:stripe_checkout_mode) { 'payment' }

    let(:product) do
      create(
        :product,
        account:,
        stripe_checkout_mode:,
        price_cents:,
        price_without_tax_cents:,
        price_recurring_interval:
      )
    end

    before do
      allow(Stripe::Price).to receive(:create).and_return(
        OpenStruct.new(id: 'stripe_price_id')
      )
    end

    let(:subject) do
      Stripe::CreatePriceService.call(
        product:
      )
    end

    context 'with price_cents > 0 and price_without_tax_cents > 0' do
      let(:price_recurring_interval) { nil }
      let(:price_without_tax_cents) do
        1000
      end
      let(:price_cents) do
        5000
      end
      it 'creates a stripe price with tax_behavior exclusive' do
        subject
        expect(Stripe::Price).to have_received(:create).exactly(2).times
        expect(Stripe::Price).to have_received(:create).with(
          {
            unit_amount: 1000,
            currency: 'EUR',
            product: 'stripe_live_product_id',
            tax_behavior: 'exclusive'
          },
          {
            api_key: ENV.fetch('STRIPE_PLATFORM_SECRET_KEY', nil),
            stripe_account: 'acct_1IsyEcKKjaxwtHS6'
          }
        )
        expect(Stripe::Price).to have_received(:create).with(
          {
            unit_amount: 1000,
            currency: 'EUR',
            product: 'stripe_test_product_id',
            tax_behavior: 'exclusive'
          },
          {
            api_key: ENV.fetch('STRIPE_PLATFORM_TEST_SECRET_KEY', nil),
            stripe_account: 'acct_1IsyEcKKjaxwtHS6'
          }
        )
      end

      it 'updates the stripe_price_id column in product' do
        subject
        expect(product.stripe_live_price_id).to eq('stripe_price_id')
        expect(product.stripe_test_price_id).to eq('stripe_price_id')
      end
    end

    context 'when stripe_checkout_mode_subscription' do
      let(:price_recurring_interval) { 'month' }
      let(:stripe_checkout_mode) { 'subscription' }
      let(:price_without_tax_cents) do
        1000
      end
      let(:price_cents) do
        2000
      end
      it 'creates a stripe price with a recurring interval' do
        subject
        expect(Stripe::Price).to have_received(:create).exactly(2).times

        expect(Stripe::Price).to have_received(:create).with(
          {
            unit_amount: 1000,
            currency: 'EUR',
            product: 'stripe_live_product_id',
            tax_behavior: 'exclusive',
            recurring: {
              interval: 'month'
            }
          },
          {
            api_key: ENV.fetch('STRIPE_PLATFORM_SECRET_KEY', nil),
            stripe_account: 'acct_1IsyEcKKjaxwtHS6'
          }
        )
        expect(Stripe::Price).to have_received(:create).with(
          {
            unit_amount: 1000,
            currency: 'EUR',
            product: 'stripe_test_product_id',
            tax_behavior: 'exclusive',
            recurring: {
              interval: 'month'
            }
          },
          {
            api_key: ENV.fetch('STRIPE_PLATFORM_TEST_SECRET_KEY', nil),
            stripe_account: 'acct_1IsyEcKKjaxwtHS6'
          }
        )
      end

      it 'updates the stripe_price_id column in product' do
        subject
        expect(product.stripe_live_price_id).to eq('stripe_price_id')
        expect(product.stripe_test_price_id).to eq('stripe_price_id')
      end
    end
  end
end
