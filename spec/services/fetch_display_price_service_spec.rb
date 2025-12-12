require 'rails_helper'

RSpec.describe FetchDisplayPriceService do
  describe '#call' do
    let(:account) { create(:account, :with_default_currency_usd, :with_currency_eur) }
    let(:product) { create(:product, account:, display_price_kind: 'price_without_tax') }

    before do
      allow_any_instance_of(Money).to receive(:exchange_to).and_return(double(cents: 100))
      allow(product.default_display_price.bank).to receive(:update_rates)
    end

    context 'when product is in tiered mode' do
      before do
        product.acquisition_mode = 'tiered'
        product.price_tiers = [
          build(:price_tier, min: 1, max: 5, price_without_tax_cents: 1000, price_with_tax_cents: 1000),
          build(:price_tier, min: 6, max: 10, price_without_tax_cents: 1900, price_with_tax_cents: 1900)
        ]
        product.save(validate: false)
      end

      it 'should return the price of the right tier with currency' do
        service = FetchDisplayPriceService.new(product, 'USD', 4)
        result = service.call
        expect(result).to be_a(Hash)
        expect(result[:price_cents]).to eq(1000)
        expect(result[:currency_code]).to eq('USD')
      end

      it 'should return price_with_tax when display_price_kind is price_with_tax' do
        product.display_price_kind = 'price_with_tax'
        service = FetchDisplayPriceService.new(product, 'USD', 4)
        result = service.call
        expect(result).to be_a(Hash)
        expect(result[:price_cents]).to eq(1000) # price_with_tax_cents from tier
        expect(result[:currency_code]).to eq('USD')
      end
    end

    context 'when selected currency is the default currency' do
      it 'returns default_display_price_cents with default currency' do
        service = FetchDisplayPriceService.new(product, 'USD')
        result = service.call
        expect(result).to be_a(Hash)
        expect(result[:price_cents]).to eq(product.default_display_price_cents)
        expect(result[:currency_code]).to eq('USD')
      end
    end

    context 'when selected currency is not the default currency and price is positive' do
      let(:product) do
        create(:product, account:,
                         price_cents_currencies: [build(:product_price, currency: 'EUR', price_without_tax_cents: 200, price_with_tax_cents: 300)],
                         display_price_kind: 'price_without_tax')
      end

      it 'returns price in selected currency' do
        service = FetchDisplayPriceService.new(product, 'EUR')
        result = service.call
        expect(result).to be_a(Hash)
        expect(result[:price_cents]).to eq(200)
        expect(result[:currency_code]).to eq('EUR')
      end
    end

    context 'when selected currency is not the default currency and price is non existent' do
      let(:product) do
        create(:product, account:,
                         price_cents_currencies: [build(:product_price, currency: 'EUR', price_without_tax_cents: nil, price_with_tax_cents: 300)])
      end

      it 'returns converted price in selected currency' do
        service = FetchDisplayPriceService.new(product, 'EUR')
        result = service.call
        expect(result).to be_a(Hash)
        expect(result[:price_cents]).to eq(100)
        expect(result[:currency_code]).to eq('EUR')
      end
    end

    context 'when currency is unavailable' do
      let(:product) do
        create(:product, account:,
                         price_cents_currencies: [build(:product_price, currency: 'EUR', price_without_tax_cents: nil, price_with_tax_cents: 300)])
      end

      before do
        allow_any_instance_of(Money).to receive(:exchange_to).and_raise(CurrencyUnavailable)
      end

      it 'returns default price with default currency' do
        service = FetchDisplayPriceService.new(product, 'EUR')
        result = service.call
        expect(result).to be_a(Hash)
        expect(result[:price_cents]).to eq(product.default_display_price_cents)
        expect(result[:currency_code]).to eq('USD')
      end
    end
  end
end
