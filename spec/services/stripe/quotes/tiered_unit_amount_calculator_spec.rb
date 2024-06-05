require 'rails_helper'

RSpec.describe Stripe::Quotes::TieredUnitAmountCalculator do
  describe '#call' do
    let(:account) { create(:account, :with_global_config, :with_default_currency_eur, :with_default_language_fr) }
    subject { described_class.new(product:, quantity:).call }

    let(:product) { create(:product, price_tiers:, account:) }
    let(:price_tiers) do
      [
        { 'min' => 1, 'max' => 10, 'price_without_tax_cents' => 1000 },
        { 'min' => 11, 'max' => nil, 'price_without_tax_cents' => 900 }
      ]
    end

    context 'when quantity falls within a tier' do
      let(:quantity) { 5 }

      it 'returns the correct unit amount' do
        expect(subject).to eq(1000)
      end
    end

    context 'when quantity exceeds all tiers' do
      let(:quantity) { 15 }

      it 'returns the unit amount of the last tier' do
        expect(subject).to eq(900)
      end
    end

    context 'when no tier is found' do
      let(:quantity) { 0 }

      it 'raises an error' do
        expect { subject }.to raise_error('No tier found')
      end
    end
  end
end
