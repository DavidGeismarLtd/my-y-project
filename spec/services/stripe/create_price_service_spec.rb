require 'rails_helper'

RSpec.describe Stripe::CreatePriceService do
  describe '.call' do
    let(:account) do
      create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr)
    end
    let!(:shop) { create(:shop, account:) }
    let(:acquisition_mode) { 'payment' }

    let(:price_cents_currencies) { nil }

    let(:product) do
      create(
        :product,
        account:,
        acquisition_mode:,
        default_price_with_tax_cents:,
        default_price_without_tax_cents:,
        price_recurring_interval:,
        price_cents_currencies:
      )
    end

    before do
      allow(Stripe::Price).to receive(:create).and_return(
        OpenStruct.new(id: 'stripe_price_id')
      )
      allow(Stripe::TieredPriceCreatorService).to receive(:call).and_return(true)
    end

    let(:subject) do
      Stripe::CreatePriceService.call(
        product:
      )
    end

    context 'with  acquisition_mode tiered_with_subscription' do
      let(:acquisition_mode) { 'tiered_with_subscription' }
      let(:price_recurring_interval) { 'month' }
      let(:default_price_without_tax_cents) { nil }
      let(:default_price_with_tax_cents) { nil }
      it 'calls Stripe::TieredPriceCreatorService' do
        subject
        expect(Stripe::TieredPriceCreatorService).to have_received(:call).exactly(2).times.with(
          product,
          anything
        )
      end
    end

    context 'with price_cents > 0 and price_without_tax_cents > 0' do
      let(:price_recurring_interval) { nil }
      let(:default_price_without_tax_cents) do
        1000
      end
      let(:default_price_with_tax_cents) do
        5000
      end
      it 'creates a stripe price with tax_behavior exclusive' do
        subject
        expect(Stripe::Price).to have_received(:create).exactly(2).times.with(
          {
            unit_amount: 1000,
            currency: 'EUR',
            product: anything,
            tax_behavior: 'exclusive'
          }, {
            api_key: anything,
            stripe_account: anything
          }
        )
      end

      it 'updates the stripe_price_id column in product' do
        subject
        expect(product.stripe_live_price_id).to eq('stripe_price_id')
        expect(product.stripe_test_price_id).to eq('stripe_price_id')
      end
    end

    context 'with multiple currencies' do
      let(:price_recurring_interval) { nil }
      let(:default_price_without_tax_cents) do
        1000
      end
      let(:default_price_with_tax_cents) do
        5000
      end
      let(:price_cents_currencies) do
        [
          build(:product_price, currency: 'USD', price_without_tax_cents: 1000, price_with_tax_cents: 5000)
        ]
      end
      before do
        create(:accounts_currency, account:, currency: create(:currency, code: 'USD'))
      end

      it 'creates a stripe price with tax_behavior exclusive' do
        subject
        expect(Stripe::Price).to have_received(:create).exactly(2).times.with(
          {
            unit_amount: product.default_price_without_tax_cents,
            currency: 'EUR',
            product: anything,
            tax_behavior: 'exclusive',
            currency_options: {
              'usd' => {
                unit_amount: 1000,
                tax_behavior: 'exclusive'
              }
            }
          }, {
            api_key: anything,
            stripe_account: anything
          }
        )
      end
    end

    context 'when acquisition_mode_subscription' do
      let(:price_recurring_interval) { 'month' }
      let(:acquisition_mode) { 'subscription' }
      let(:default_price_without_tax_cents) do
        1000
      end
      let(:default_price_with_tax_cents) do
        2000
      end
      it 'creates a stripe price with a recurring interval' do
        subject
        expect(Stripe::Price).to have_received(:create).exactly(2).times.with(
          {
            unit_amount: 1000,
            currency: 'EUR',
            product: anything,
            tax_behavior: 'exclusive',
            recurring: {
              interval: 'month'
            }
          },
          {
            api_key: anything,
            stripe_account: anything
          }
        )
        # TODO: FIX
        # %w[STRIPE_PLATFORM_TEST_SECRET_KEY STRIPE_PLATFORM_SECRET_KEY].each do |mode|
        #   expect(Stripe::Price).to have_received(:create).with(
        #     {
        #       unit_amount: 1000,
        #       currency: 'EUR',
        #       product: "prod_MtDCZsqdup6rmp",
        #       tax_behavior: 'exclusive',
        #       recurring: {
        #         interval: 'month'
        #       }
        #     },
        #     {
        #       api_key: ENV.fetch(mode, nil),
        #       stripe_account: 'acct_1IsyEcKKjaxwtHS6'
        #     }
        #   )
        # end
      end

      it 'updates the stripe_price_id column in product' do
        subject
        expect(product.stripe_live_price_id).to eq('stripe_price_id')
        expect(product.stripe_test_price_id).to eq('stripe_price_id')
      end
    end
  end
end
