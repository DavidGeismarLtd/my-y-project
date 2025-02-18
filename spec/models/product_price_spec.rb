require 'rails_helper'

RSpec.describe ProductPrice, type: :model do
  let(:instance) { build(:product_price, price_without_tax_cents: 55, price_with_tax_cents: 55) }
  let(:currencies) { [build(:currency, :eur)] }

  before do
    allow(instance.parent.account).to receive(:currencies).and_return(currencies)
  end

  it 'should be valid' do
    expect(instance.valid?).to eq true
  end

  describe 'Given the currency has not been defined in the account' do
    let(:instance) { build(:product_price, currency: 'YEN') }

    it 'shouldn\'t be valid' do
      expect(instance.valid?).to eq false
      expect(instance.errors[:currency]).to eq [I18n.t("activemodel.errors.models.product_price.attributes.currency.invalid_currency_code")]
    end
  end

  describe 'Given the price_without_tax_cents is not a number' do
    let(:instance) { build(:product_price, price_without_tax_cents: 'abc') }

    it 'shouldn\'t be valid' do
      expect(instance.valid?).to eq false
      # expect(instance.errors[:price_without_tax_cents]).to eq ['n\'est pas un nombre']
    end
  end
end
