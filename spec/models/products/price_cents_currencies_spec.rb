require 'rails_helper'

RSpec.describe 'Product - multicurrency', type: :model do
  # Replace with your account creation logic
  let(:account) do
    create(:account, :with_global_config, :with_default_language_fr, :with_default_currency_eur, :with_currency_usd)
  end
  let(:product) { build(:product, account:) }

  it 'returns a defaut list of prices' do
    expect(product.price_cents_currencies.map(&:currency)).to eq(['USD'])
  end

  context 'price_cents_currencies validation' do
    it 'adds error for invalid price_cents_currencies' do
      product.price_cents_currencies = 'invalid_string'
      product.valid?
      expect(product.errors[:price_cents_currencies]).to eq(['n\'est pas valide'])
    end

    it 'adds error for invalid currency code' do
      product.price_cents_currencies = [{ 'currency' => 'INVALID_CURRENCY', 'price_without_tax' => 100,
                                          'price_with_tax' => 120 }]
      product.valid?
      expect(product.errors[:price_cents_currencies]).to eq(['n\'est pas valide'])
      expect(product.price_cents_currencies.first.errors[:currency]).to eq(['a une devise inconnue pour ce compte'])
    end

    it 'adds error for invalid price options' do
      product.price_cents_currencies = { 'USD' => 'INVALID' }
      expect { product.valid? }.to raise_error(StoreModel::Types::CastError)
    end

    it 'adds error for price options not containing price_with_tax and price_without_tax' do
      product.price_cents_currencies = [{ 'currency' => 'USD', 'invalid_option' => 100, 'price_with_tax_cents' => 120 }]
      product.valid?
      expect(product.errors[:price_cents_currencies]).to eq(['n\'est pas valide'])
      expect(product.price_cents_currencies.first.errors[:price_without_tax_cents]).to eq(['doit être rempli(e)'])
    end
  end
end
