require 'rails_helper'

RSpec.describe PriceTier, type: :model do
  let(:instance) { build(:price_tier, min: 1, max: 10, price_without_tax_cents: 55, price_with_tax_cents: 55) }
  let(:currencies) { [build(:currency, :eur)] }

  before do
    allow(instance.parent.account).to receive(:currencies).and_return(currencies)
  end

  it 'should be valid' do
    expect(instance.valid?).to eq true
  end

  describe 'Given the min is greater than the max' do
    let(:instance) { build(:price_tier, min: 10, max: 1) }

    it 'shouldn\'t be valid' do
      expect(instance.valid?).to eq false
      expect(instance.errors[:min]).to eq ['must be less than max']
    end
  end
  describe 'Given the price_without_tax_cents is not a number' do
    let(:instance) { build(:price_tier, price_without_tax_cents: 'abc') }

    it 'shouldn\'t be valid' do
      expect(instance.valid?).to eq false
      expect(instance.errors[:price_without_tax_cents]).to eq ['n\'est pas un nombre']
    end
  end
end
