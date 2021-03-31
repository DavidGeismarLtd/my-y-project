require 'rails_helper'

RSpec.describe ApplicationFeeCalculator do
  describe '.perform' do
    subject do
      ApplicationFeeCalculator.call(current_month_revenue, transaction_amount)
    end

    context 'the post transaction current month revenue is < 1000 €' do
      let(:current_month_revenue) { 100 * 100 }
      let(:transaction_amount) { 200 * 100 }
      it 'returns the correct application fee' do
        expect(subject).to eq((10 * 200 * 100 / 100) + 75)
      end
    end

    context 'the post transaction current month revenue is > 1000 and < 10000 €' do
      let(:current_month_revenue) { 2000 * 100 }
      let(:transaction_amount) { 200 * 100 }
      it 'returns the correct application fee' do
        expect(subject).to eq((7.5 * 200 * 100 / 100) + 75)
      end
    end

    context 'the post transaction current month revenue is  > 10000 €' do
      let(:current_month_revenue) { 11_000 * 100 }
      let(:transaction_amount) { 200 * 100 }
      it 'returns the correct application fee' do
        expect(subject).to eq((5 * 200 * 100 / 100) + 75)
      end
    end
  end
end
