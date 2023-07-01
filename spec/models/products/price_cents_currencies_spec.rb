require 'rails_helper'

RSpec.describe 'Product - multicurrency', type: :model do
  # Replace with your account creation logic
  let(:account) do
    create(:account, :with_global_config, :with_default_language_fr, :with_default_currency_eur, :with_currency_usd)
  end
  let(:product) { build(:product, account:) }

  context 'price_cents_currencies validation' do
    it 'adds error for invalid price_cents_currencies' do
      product.price_cents_currencies = 'invalid_string'
      product.valid?
      expect(product.errors[:price_cents_currencies]).to include('must be a hash')
    end

    it 'adds error for invalid currency code' do
      product.price_cents_currencies = { 'INVALID_CURRENCY' => { 'price_without_tax' => 100, 'price_with_tax' => 120 } }
      product.valid?
      expect(product.errors[:price_cents_currencies]).to include('has invalid currency code')
    end

    it 'adds error for invalid price options' do
      product.price_cents_currencies = { 'USD' => 'INVALID' }
      product.valid?
      expect(product.errors[:price_cents_currencies]).to include('USD price_option must be a hash')
    end

    it 'adds error for price options not containing price_with_tax and price_without_tax' do
      product.price_cents_currencies = { 'USD' => { 'invalid_option' => 100, 'price_with_tax_cents' => 120 } }
      product.valid?
      expect(product.errors[:price_cents_currencies]).to include('prices options should only include price_without_tax_cents and price_with_tax_cents')
    end

    it 'adds error for zero amount' do
      product.price_cents_currencies = { 'USD' => { 'price_without_tax_cents' => 0, 'price_with_tax_cents' => 120 } }
      product.valid?
      expect(product.errors[:price_cents_currencies]).to include('price_without_tax_cents in USD invalid price value')
    end

    it 'adds error for invalid amount' do
      product.price_cents_currencies = { 'USD' => { 'price_without_tax_cents' => 'INVALID',
                                                    'price_with_tax_cents' => 120 } }
      product.valid?
      expect(product.errors[:price_cents_currencies]).to include('price_without_tax_cents in USD invalid price value')
    end

    it 'does not add error for valid price_cents_currencies' do
      product.price_cents_currencies = { 'USD' => { 'price_without_tax_cents' => 100, 'price_with_tax_cents' => 120 } }
      product.valid?
      expect(product.errors[:price_cents_currencies]).to be_empty
    end
  end
end
