# spec/services/users/compute_activation_date_service_spec.rb

require 'rails_helper'

describe Users::ComputeActivationDateService do
  describe '#call' do
    context 'when no products are provided' do
      it 'returns nil' do
        result = described_class.call(products: [])
        expect(result).to be_nil
      end
    end

    context 'when products are provided' do
      let(:product1) { build(:product, activation_date: Date.new(2023, 1, 15)) }
      let(:product2) { build(:product, activation_date: Date.new(2023, 1, 10)) }
      let(:product3) { build(:product, activation_date: Date.new(2023, 1, 20)) }

      context 'with multiple products having activation dates' do
        it 'returns the earliest activation date' do
          result = described_class.call(products: [product1, product2, product3])
          expect(result).to eq(Date.new(2023, 1, 10))
        end
      end

      context 'when some products have nil activation dates' do
        let(:product4) { build(:product, activation_date: nil) }

        it 'ignores nil dates and returns earliest valid activation date' do
          result = described_class.call(products: [product1, product2, product4])
          expect(result).to eq(Date.new(2023, 1, 10))
        end
      end

      context 'when all products have nil activation dates' do
        let(:product4) { build(:product, activation_date: nil) }
        let(:product5) { build(:product, activation_date: nil) }

        it 'returns nil' do
          result = described_class.call(products: [product4, product5])
          expect(result).to be_nil
        end
      end
    end
  end
end
