require 'rails_helper'

RSpec.describe ApplicationFeeCalculator do
  describe '.perform' do
    let(:account) do
      create(
        :account,
        current_month_revenue: current_month_revenue
      )
    end
    subject do
      ApplicationFeeCalculator.call(
        account,
        transaction_amount
      )
    end
    context 'with default payment_configuration' do
      context 'the post transaction current month revenue is < 1000 €' do
        let(:current_month_revenue) { 100 * 100 }
        let(:transaction_amount) { 200 * 100 }
        it 'returns the correct application fee' do
          expect(subject).to eq((7.5 * 200 * 100 / 100) + 0.0)
        end
      end

      context 'the post transaction current month revenue is > 1000 and < 10000 €' do
        let(:current_month_revenue) { 2000 * 100 }
        let(:transaction_amount) { 200 * 100 }
        it 'returns the correct application fee' do
          expect(subject).to eq((5.0 * 200 * 100 / 100) + 0.0)
        end
      end

      context 'the post transaction current month revenue is  > 10000 €' do
        let(:current_month_revenue) { 11_000 * 100 }
        let(:transaction_amount) { 200 * 100 }
        it 'returns the correct application fee' do
          expect(subject).to eq((3.5 * 200 * 100 / 100) + 0.0)
        end
      end
    end

    context 'with custom payment_configuration' do
      let(:account) do
        create(:account,
               current_month_revenue: current_month_revenue,
               payment_config: {
                 first_tier_percentage: 7.5,
                 second_tier_percentage: 7.5,
                 third_tier_percentage: 5,
                 fixed_fee: 25
               })
      end
      context 'the post transaction current month revenue is < 1000 €' do
        let(:current_month_revenue) { 100 * 100 }
        let(:transaction_amount) { 200 * 100 }
        it 'returns the correct application fee' do
          expect(subject).to eq((7.5 * 200 * 100 / 100) + 25)
        end
      end

      context 'the post transaction current month revenue is > 1000 and < 10000 €' do
        let(:current_month_revenue) { 2000 * 100 }
        let(:transaction_amount) { 200 * 100 }
        it 'returns the correct application fee' do
          expect(subject).to eq((7.5 * 200 * 100 / 100) + 25)
        end
      end

      context 'the post transaction current month revenue is  > 10000 €' do
        let(:current_month_revenue) { 11_000 * 100 }
        let(:transaction_amount) { 200 * 100 }
        it 'returns the correct application fee' do
          expect(subject).to eq((5 * 200 * 100 / 100) + 25)
        end
      end
    end
  end
end
